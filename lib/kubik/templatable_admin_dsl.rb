# frozen_string_literal: true

module Kubik
  # ActiveAdmin DSL: index scopes, filters, and form input — only when +content_template+ exists.
  module TemplatableAdminDsl
    include TemplatableAdminFormInput

    def kubik_templatable_admin
      klass = config.resource_class_name.constantize
      return unless Kubik::ContentResourceAdmin.model_templatable?(klass)

      send(:permit_params, :content_template)
      filter :content_template

      scope "All", default: true do |relation|
        relation.not_content_templates
      end
      scope :content_templates, ->(rel) { rel.content_templates }, label: "Templates"

      controller do
        helper_method :kubik_content_template_form?

        def kubik_content_template_form?(record = nil)
          record ||= resource
          Kubik::TemplatableAdminFormInput.content_template_form?(record)
        end

        def build_new_resource
          super.tap do |resource|
            next unless resource.class.kubik_content_template_supported?

            if ActiveModel::Type::Boolean.new.cast(params[:content_template])
              resource.content_template = true
            end
          end
        end

        before_action only: :update do
          param_key = active_admin_config.param_key
          params[param_key]&.delete(:content_template)
          params[param_key]&.delete("content_template")
        end
      end

      action_item :new_content_template, only: :index do
        link_to "Create a new template", new_resource_path(content_template: true)
      end
    end

    def kubik_content_template_form_banner(record)
      return unless Kubik::TemplatableAdminFormInput.content_template_form?(record)

      render partial: "kubik_templatable/admin/content_template_form_banner", locals: { record: record }
    end

    alias kubik_content_template_tab_banner kubik_content_template_form_banner

    def kubik_content_template_form?(record)
      Kubik::TemplatableAdminFormInput.content_template_form?(record)
    end
  end
end