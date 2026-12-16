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

    def kubik_content_template_form_input(form)
      return unless Kubik::ContentResourceAdmin.model_templatable?(form.object.class)
      return if form.object.persisted?
      return unless form.object.content_template?

      form.input :content_template, as: :hidden, input_html: { value: true }
    end
  end
end