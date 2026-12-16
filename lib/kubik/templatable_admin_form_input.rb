# frozen_string_literal: true

module Kubik
  # Callable from ActiveAdmin form blocks (`form do |f|` / `f.inputs`).
  module TemplatableAdminFormInput
    def kubik_content_template_form_input(form)
      return unless Kubik::ContentResourceAdmin.model_templatable?(form.object.class)

      if form.object.persisted?
        kubik_content_template_status_display(form)
        return
      end

      form.input :content_template,
                 label: "Content template",
                 hint: "Choose now if this is an admin-only starter for duplication. Cannot be changed after save."
    end

    def kubik_content_template_status_display(form)
      return unless form.object.content_template?

      form.input :content_template,
                 as: :boolean,
                 input_html: { disabled: true },
                 hint: "Set at creation. Use Duplicate on the show page to create a publishable copy."
    end
  end
end