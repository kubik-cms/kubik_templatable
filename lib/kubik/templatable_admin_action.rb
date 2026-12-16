# frozen_string_literal: true

module Kubik
  module TemplatableAdminAction
    extend ActiveSupport::Concern

    def self.included(base)
      route_key = base.config.resource_name.singular_route_key
      duplicate_path_helper = "duplicate_content_template_admin_#{route_key}_path"

      base.send(:member_action, :duplicate_content_template, method: :post) do
        if resource.content_template?
          copy = resource.duplicate_as_new_record!
          redirect_to edit_resource_path(copy),
                      notice: "Created from template. Update the title and slug before publishing."
        else
          redirect_to resource_path(resource), alert: "Only content templates can be duplicated."
        end
      end

      base.send(:action_item, :duplicate_content_template,
                only: :show,
                if: proc {
                  resource.class.kubik_content_template_supported? && resource.content_template?
                }) do
        link_to "Duplicate",
                send(duplicate_path_helper, resource),
                method: :post,
                data: { confirm: "Create a new unpublished copy from this template?" }
      end
    end
  end
end