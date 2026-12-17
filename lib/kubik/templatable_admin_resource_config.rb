# frozen_string_literal: true

module Kubik
  # Per-resource ActiveAdmin tweaks for content templates (publish actions, labels, index duplicate).
  module TemplatableAdminResourceConfig
    module IndexTableForDuplicateAction
      def kubik_content_template_duplicate_index_action(record)
        return unless record.content_template?

        route_key = active_admin_config.resource_name.singular_route_key
        path_helper = :"duplicate_content_template_admin_#{route_key}_path"
        item "Duplicate",
             send(path_helper, record),
             method: :post,
             class: "member_link",
             data: { confirm: "Create a new unpublished copy from this template?" }
      end
    end

    class << self
      def apply!(config)
        klass = config.resource_class
        return unless defined?(Kubik::ContentResourceAdmin) && Kubik::ContentResourceAdmin.model_templatable?(klass)
        return if config.instance_variable_defined?(:@kubik_content_template_admin_applied)

        config.instance_variable_set(:@kubik_content_template_admin_applied, true)

        configure_publish_action_items!(config)
        configure_show_action_items!(config)

        config.controller do
          before_action :kubik_set_content_template_page_title, only: %i[edit show]

          def kubik_set_content_template_page_title
            return unless resource&.content_template?

            @page_title = "Edit template" if action_name == "edit"
          end
        end
      end

      private

      def configure_publish_action_items!(config)
        %i[publish unpublish].each do |name|
          item = config.action_items.find { |ai| ai.name == name }
          next unless item

          opts = item.instance_variable_get(:@options)
          prior = opts[:if]
          opts[:if] = proc {
            allowed = prior.is_a?(Proc) ? instance_exec(&prior) : true
            allowed && !resource.content_template?
          }
        end
      end

      def configure_show_action_items!(config)
        config.remove_action_item(:edit)
        config.remove_action_item(:destroy)

        config.add_action_item(:edit, only: :show, priority: 10) do
          next unless controller.action_methods.include?("edit") && authorized?(ActiveAdmin::Auth::EDIT, resource)

          localizer = ActiveAdmin::Localizers.resource(active_admin_config)
          label = resource.content_template? ? "Edit template" : localizer.t(:edit_model)
          link_to label, edit_resource_path(resource)
        end

        config.add_action_item(:destroy, only: :show, priority: 20) do
          next unless controller.action_methods.include?("destroy") && authorized?(ActiveAdmin::Auth::DESTROY, resource)

          localizer = ActiveAdmin::Localizers.resource(active_admin_config)
          label = resource.content_template? ? "Delete template" : localizer.t(:delete_model)
          link_to label,
                  resource_path(resource),
                  method: :delete,
                  data: { confirm: localizer.t(:delete_confirmation) }
        end
      end
    end
  end
end