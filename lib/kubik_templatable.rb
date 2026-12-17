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

      initializer "kubik_templatable.active_admin" do |app|
        app.config.to_prepare do
          if defined?(ActiveAdmin::ResourceDSL)
            ActiveAdmin::ResourceDSL.include(Kubik::TemplatableAdminDsl)
          end

          if defined?(ActiveAdmin::Views::ActiveAdminForm)
            ActiveAdmin::Views::ActiveAdminForm.include(Kubik::TemplatableAdminFormInput)
          end

          next unless defined?(ActiveAdmin::Views::IndexAsTable::IndexTableFor)

          duplicate_action = Kubik::TemplatableAdminResourceConfig::IndexTableForDuplicateAction
          unless ActiveAdmin::Views::IndexAsTable::IndexTableFor.include?(duplicate_action)
            ActiveAdmin::Views::IndexAsTable::IndexTableFor.include(duplicate_action)
          end
        end
      end

      config.after_initialize do
        next unless defined?(ActiveAdmin)

        ActiveAdmin.application.load!

        ActiveAdmin.application.namespace(:admin).resources.each do |resource_config|
          next unless resource_config.respond_to?(:resource_class)

          Kubik::TemplatableAdminResourceConfig.apply!(resource_config)
        end
      end

      initializer "kubik_templatable.assets" do |app|
        %w[javascripts stylesheets].each do |asset_dir|
          path = root.join("app", "assets", asset_dir)
          app.config.assets.paths << path.to_s if path.directory?
        end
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
  require "kubik/templatable_admin_resource_config"
end