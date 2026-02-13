# frozen_string_literal: true

require_relative 'obituary/version'
require_relative 'obituary/configuration'
require_relative 'obituary/dependency_resolver'
require_relative 'obituary/repository_finder'
require_relative 'obituary/archive_checker'
require_relative 'obituary/result'
require_relative 'obituary/runner'
require_relative 'obituary/cli'
require_relative 'obituary/rspec'

module Obituary
  class Error < StandardError; end

  class << self
    def configure
      yield(configuration)
    end

    def configuration
      @configuration ||= Configuration.load
    end
  end
end
