# frozen_string_literal: true

module Kubik
  class ContentDuplicator
    META_TAG_EXCEPT = %w[id metatagable_id metatagable_type created_at updated_at].freeze

    def initialize(source)
      @source = source
      @config = source.kubik_templatable_duplicate_config
    end

    def call
      unless @source.class.kubik_content_template_supported?
        raise KubikTemplatable::Error, "content_template column is not available on #{@source.class.name}"
      end

      target = @source.class.new
      ActiveRecord::Base.transaction do
        assign_attributes(target)
        apply_identity(target)
        target.content_template = false if target.has_attribute?(:content_template)
        reset_publish_state(target)
        mark_duplicating_from_template(target)
        target.save!
        copy_uploads(target)
        copy_meta_tag(target)
      end
      target
    end

    private

    def assign_attributes(target)
      target.assign_attributes(attribute_slice)
    end

    def attribute_slice
      attrs = @source.attributes.symbolize_keys
      except = except_keys
      attrs.except(*except)
    end

    def except_keys
      extra = Array(@config[:except]).map(&:to_sym)
      Kubik::Templatable::DUPLICATE_ALWAYS_EXCEPT + extra
    end

    def apply_identity(target)
      label_key = identity_label_key
      return unless label_key && target.has_attribute?(label_key)

      base = @source.public_send(label_key).to_s
      suffix = @config.fetch(:copy_label_suffix, " (copy)")
      target.public_send("#{label_key}=", "#{base}#{suffix}")

      target.slug = nil if target.respond_to?(:slug=)
    end

    def identity_label_key
      @config[:identity_label] ||
        (%i[title name].find { |key| @source.has_attribute?(key) })
    end

    def mark_duplicating_from_template(target)
      return unless target.respond_to?(:duplicating_from_content_template=)

      target.duplicating_from_content_template = true
    end

    def reset_publish_state(target)
      if target.has_attribute?(:published_at)
        target.published_at = nil
      elsif target.has_attribute?(:published)
        target.published = false
      end

      target.featured = false if target.has_attribute?(:featured)
      target.broken_booking_link = false if target.has_attribute?(:broken_booking_link)
    end

    def copy_uploads(target)
      one = Array(@config.dig(:uploads, :one))
      many = Array(@config.dig(:uploads, :many))

      one.each { |name| copy_one_upload(target, name) }
      many.each { |name| copy_many_uploads(target, name) }
    end

    def copy_one_upload(target, association_name)
      upload = @source.public_send(association_name)
      return if upload.blank? || upload.kubik_media_upload_id.blank?

      target.public_send(:"create_#{association_name}!", kubik_media_upload_id: upload.kubik_media_upload_id)
    end

    def copy_many_uploads(target, association_name)
      uploads = @source.public_send(association_name).to_a
      uploads.each do |upload|
        next if upload.kubik_media_upload_id.blank?

        attrs = { kubik_media_upload_id: upload.kubik_media_upload_id }
        attrs[:position] = upload.position if upload.has_attribute?(:position)
        target.public_send(association_name).create!(attrs)
      end
    end

    def copy_meta_tag(target)
      return unless copy_meta_tag?
      return unless @source.respond_to?(:meta_tag) && @source.meta_tag

      meta = @source.meta_tag
      target.build_meta_tag(meta.attributes.except(*META_TAG_EXCEPT))
      target.save!

      copy_meta_tag_uploads(meta, target.meta_tag)
    end

    def copy_meta_tag_uploads(source_meta, target_meta)
      return unless target_meta

      %i[og_image_upload twitter_image_upload].each do |name|
        next unless source_meta.respond_to?(name) && target_meta.respond_to?(name)

        upload = source_meta.public_send(name)
        next if upload.blank? || upload.kubik_media_upload_id.blank?

        target_meta.public_send(:"create_#{name}!", kubik_media_upload_id: upload.kubik_media_upload_id)
      end
    end

    def copy_meta_tag?
      @config.fetch(:meta_tag, true)
    end
  end
end