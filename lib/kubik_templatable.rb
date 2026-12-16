# frozen_string_literal: true

module KubikTemplatable
  class Error < StandardError; end

  module Rails
    class Engine < ::Rails::Engine
      isolate_namespace KubikTemplatable

      initializer "kubik_templatable.content_resource_admin", after: :load_config_initializers do
        Kubik::ContentResourceAdmin.extend(Kubik::ContentResourceAdminTemplatable) if defined?(Kubik::ContentResourceAdmin)
        Kubik::ContentResourceAdminSupport.singleton_class.prepend(Kubik::ContentResourceAdminTemplatableSupport)
      end

      initializer "kubik_templatable.active_admin_dsl", after: :load_config_initializers do
        next unless defined?(ActiveAdmin::ResourceDSL)

        ActiveAdmin::ResourceDSL.include(Kubik::TemplatableAdminDsl)
      end

      initializer "kubik_templatable.active_admin_form", after: :load_config_initializers do
        next unless defined?(ActiveAdmin::Views::ActiveAdminForm)

        ActiveAdmin::Views::ActiveAdminForm.include(Kubik::TemplatableAdminFormInput)
      end
    end
  end
end

module Kubik
  require "kubik/templatable/publishable_overrides"
  require "kubik/templatable"
  require "kubik/content_duplicator"
  require "kubik/templatable_admin_action"
  require "kubik/content_resource_admin_templatable"
  require "kubik/content_resource_admin_templatable_support"
  require "kubik/templatable_admin_form_input"
  require "kubik/templatable_admin_dsl"
end