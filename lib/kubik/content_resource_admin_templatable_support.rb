# frozen_string_literal: true

module Kubik
  module ContentResourceAdminTemplatableSupport
    def included(dsl)
      super

      klass = dsl.config.resource_class_name.constantize
      return unless Kubik::ContentResourceAdmin.model_templatable?(klass)

      dsl.include Kubik::TemplatableAdminAction
    end
  end
end