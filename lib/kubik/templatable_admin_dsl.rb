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

      scope :content_templates, ->(rel) { rel.content_templates }, label: "Templates"

      controller do
        before_action only: :update do
          param_key = active_admin_config.model_name.param_key
          params[param_key]&.delete(:content_template)
          params[param_key]&.delete("content_template")
        end
      end
    end
  end
end