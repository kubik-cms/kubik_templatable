# frozen_string_literal: true

require "rails/generators/active_record"

module Kubik
  module Generators
    module Templatable
      class InstallGenerator < ActiveRecord::Generators::Base
        source_root File.expand_path("templates", __dir__)

        desc "Add content_template flag to common Kubik content tables"

        def db_migration
          migration_template(
            "add_content_template_to_content_tables.rb.erb",
            "db/migrate/add_content_template_to_content_tables.rb",
            migration_version: migration_version
          )
        end

        def install_notice
          say "Include Kubik::Templatable on models and run bin/rails db:migrate", :green
        end

        private

        def migration_version
          "[#{Rails::VERSION::MAJOR}.#{Rails::VERSION::MINOR}]"
        end
      end
    end
  end
end