# frozen_string_literal: true

require 'yaml'

module Obituary
  class Configuration
    DEFAULT_INCLUDE_TRANSITIVE = false
    DEFAULT_GITHUB_TOKEN_ENV = 'GITHUB_TOKEN'

    attr_accessor :include_transitive, :github_token_env, :ignore, :overrides

    def self.load(path: '.obituary.yml')
      return new unless File.exist?(path)

      raw = YAML.safe_load_file(path, aliases: false)
      data = (raw || {}).transform_keys(&:to_sym)

      new(
        include_transitive: data.fetch(:include_transitive, DEFAULT_INCLUDE_TRANSITIVE),
        github_token_env: data.fetch(:github_token_env, DEFAULT_GITHUB_TOKEN_ENV),
        ignore: Array(data[:ignore]),
        overrides: data.fetch(:overrides, {})
      )
    end

    def initialize(
      include_transitive: DEFAULT_INCLUDE_TRANSITIVE,
      github_token_env: DEFAULT_GITHUB_TOKEN_ENV,
      ignore: [],
      overrides: {}
    )
      @include_transitive = include_transitive
      @github_token_env = github_token_env
      @ignore = ignore
      @overrides = overrides
    end
  end
end
