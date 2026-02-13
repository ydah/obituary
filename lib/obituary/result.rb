# frozen_string_literal: true

module Obituary
  class Result
    attr_reader :gem_name, :repository, :archived, :error

    def initialize(gem_name:, repository:, archived:, error: nil)
      @gem_name = gem_name
      @repository = repository
      @archived = archived
      @error = error
    end
  end

  class CheckSummary
    attr_reader :results

    def initialize(results)
      @results = results
    end

    def archived_gems
      results.select { |result| result.archived == true }
    end

    def active_gems
      results.select { |result| result.archived == false }
    end

    def unresolved_gems
      results.select { |result| result.repository.nil? }
    end

    def passed?
      archived_gems.empty?
    end
  end
end
