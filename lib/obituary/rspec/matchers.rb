# frozen_string_literal: true

require 'rspec/expectations'

module Obituary
  module RSpec
    module Matchers
      ::RSpec::Matchers.define :have_archived_gems do |options = {}|
        supports_block_expectations
        match do |_|
          config = Obituary.configuration
          config = Configuration.new(
            include_transitive: config.include_transitive,
            github_token_env: config.github_token_env,
            ignore: config.ignore,
            overrides: config.overrides
          )

          config.include_transitive = options[:include_transitive] if options.key?(:include_transitive)

          @summary = Runner.new(config: config).run
          @summary.archived_gems.any?
        end

        failure_message_when_negated do |_|
          archived = @summary.archived_gems
          lines = archived.map { |result| "  - #{result.gem_name} (#{result.repository})" }
          "Expected no archived gems, but found #{archived.size}:\n#{lines.join("\n")}"
        end
      end
    end
  end
end
