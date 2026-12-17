# frozen_string_literal: true

module Kubik
  # Callable from ActiveAdmin form blocks (`form do |f|` / `f.inputs`).
  module TemplatableAdminFormInput
    def self.content_template_form?(record)
      return false unless Kubik::ContentResourceAdmin.model_templatable?(record.class)

      record.content_template?
    end

    def kubik_content_template_form?(record)
      Kubik::TemplatableAdminFormInput.content_template_form?(record)
    end

    def kubik_content_template_form_banner(record)
      return unless kubik_content_template_form?(record)

      text_node helpers.render(
        partial: "kubik_templatable/admin/content_template_form_banner",
        locals: { record: record }
      )
    end

    alias kubik_content_template_tab_banner kubik_content_template_form_banner

    # Prefer over `tabs` + per-tab banners: one callout above the `.tabs` panel.
    # The banner is a form sibling, not a child of `.tabs`, so Active Admin jQuery UI
    # tab init does not move it below the tab strip.
    def kubik_templatable_tabs(record, &block)
      kubik_content_template_form_banner(record)
      insert_tag(ActiveAdmin::Views::Tabs, &block)
    end

    def kubik_content_template_form_input(form)
      return unless Kubik::ContentResourceAdmin.model_templatable?(form.object.class)
      return if form.object.persisted?
      return unless form.object.content_template?

      form.input :content_template, as: :hidden, input_html: { value: true }
    end
  end
end