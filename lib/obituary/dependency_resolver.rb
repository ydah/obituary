# frozen_string_literal: true

require 'bundler'

module Obituary
  class DependencyResolver
    def resolve(include_transitive:)
      gems = if include_transitive
               Bundler.definition.specs.map(&:name)
             else
               Bundler.definition.dependencies.map(&:name)
             end

      gems.reject { |name| name == 'bundler' }.uniq.sort
    end
  end
end
