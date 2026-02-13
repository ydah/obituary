# frozen_string_literal: true

module Obituary
  class Runner
    def initialize(config: Obituary.configuration)
      @config = config
    end

    def run
      token = ENV.fetch(@config.github_token_env) do
        raise Obituary::Error, "Missing GitHub token in #{@config.github_token_env}"
      end

      resolver = DependencyResolver.new
      finder = RepositoryFinder.new(config: @config)
      checker = ArchiveChecker.new(github_token: token)

      gems = resolver.resolve(include_transitive: @config.include_transitive)
      gems = gems.reject { |name| @config.ignore.include?(name) }

      results = gems.map do |gem_name|
        repository = finder.find(gem_name)
        archived = repository ? checker.archived?(repository) : nil
        Result.new(gem_name: gem_name, repository: repository, archived: archived)
      rescue StandardError => e
        Result.new(gem_name: gem_name, repository: nil, archived: nil, error: e.message)
      end

      CheckSummary.new(results)
    end
  end
end
