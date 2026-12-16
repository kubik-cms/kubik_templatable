# frozen_string_literal: true

module Kubik
  module ContentResourceAdminTemplatable
    def model_templatable?(klass)
      return false unless defined?(Kubik::Templatable) && klass.included_modules.include?(Kubik::Templatable)
      return false unless klass.respond_to?(:kubik_content_template_supported?)

      klass.kubik_content_template_supported?
    end
  end
end