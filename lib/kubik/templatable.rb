# frozen_string_literal: true

module Kubik
  module Templatable
    extend ActiveSupport::Concern

    DUPLICATE_ALWAYS_EXCEPT = %i[
      id created_at updated_at slug content_template
      published_at published featured discarded_at
      aasm_state legacy_slickr_id admin_user_id published_version_id
      active_draft_id published_draft_id booking_links_checked_at broken_booking_link
    ].freeze

    class_methods do
      attr_reader :kubik_templatable_opts

      def kubik_templatable(**opts)
        @kubik_templatable_opts = opts.deep_symbolize_keys.freeze
      end

      def kubik_content_template_supported?
        return @kubik_content_template_supported if defined?(@kubik_content_template_supported)

        @kubik_content_template_supported =
          table_exists? &&
          column_names.include?("content_template")
      end

      def kubik_scope_excluding_content_templates(relation)
        return relation unless kubik_content_template_supported?

        relation.where(content_template: false)
      end

      def kubik_templatable_apply_published_scope!
        return unless kubik_content_template_supported?

        opts = kubik_publishable_opts if respond_to?(:kubik_publishable_opts)
        return unless opts

        column = opts[:column]
        type = opts[:column_type]
        scope :published, lambda {
          rel = where(content_template: false)
          case type
          when :boolean
            rel.where(column => true)
          else
            rel.where(column => ..Time.current)
          end
        }
      end
    end

    included do |base|
      if base.kubik_content_template_supported?
        base.prepend(Kubik::Templatable::PublishableOverrides) if base.included_modules.include?(Kubik::Publishable)
        base.kubik_templatable_apply_published_scope! if base.included_modules.include?(Kubik::Publishable)
        scope :content_templates, -> { where(content_template: true) }
        scope :not_content_templates, -> { where(content_template: false) }

        validate :kubik_content_template_locked_after_create, on: :update

        before_validation :kubik_clear_publish_state_for_content_template, if: :content_template?
        before_save :kubik_clear_publish_state_for_content_template, if: :content_template?
      end

      def content_template?
        return false unless self.class.kubik_content_template_supported?

        ActiveModel::Type::Boolean.new.cast(content_template)
      end

      def duplicate_as_new_record!
        unless self.class.kubik_content_template_supported?
          raise KubikTemplatable::Error, "content_template column is not available on #{self.class.name}"
        end

        Kubik::ContentDuplicator.new(self).call
      end
    end

    def kubik_templatable_duplicate_config
      self.class.kubik_templatable_opts || {}
    end

    def kubik_clear_publish_state_for_content_template
      self.published_at = nil if has_attribute?(:published_at)
      self.published = false if has_attribute?(:published)
      self.featured = false if has_attribute?(:featured)
    end

    private

    def kubik_content_template_locked_after_create
      return unless kubik_content_template_column_changed?

      errors.add(:content_template, "can only be set when creating the record")
    end

    def kubik_content_template_column_changed?
      return false unless has_attribute?(:content_template)

      will_save_change_to_content_template? || (respond_to?(:content_template_changed?) && content_template_changed?)
    end
  end
end