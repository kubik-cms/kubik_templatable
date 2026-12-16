# frozen_string_literal: true

module Kubik
  module Templatable
    # Content templates are never published; keep Kubik::Publishable semantics aligned.
    module PublishableOverrides
      def published?
        return false if content_template?

        super
      end

      def publish!(*)
        return self if content_template?

        super
      end
    end
  end
end