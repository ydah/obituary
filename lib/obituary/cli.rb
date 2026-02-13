# frozen_string_literal: true

require 'json'
require 'thor'

module Obituary
  class CLI < Thor
    desc 'check', 'Check gem dependencies for archived GitHub repositories'
    option :include_transitive, type: :boolean, default: nil, desc: 'Include transitive dependencies'
    option :config, type: :string, default: '.obituary.yml', desc: 'Path to config file'
    option :format, type: :string, default: 'text', desc: 'Output format: text or json'
    option :no_fail, type: :boolean, default: false, desc: 'Always return exit code 0'
    def check
      config = Configuration.load(path: options[:config])
      config.include_transitive = options[:include_transitive] unless options[:include_transitive].nil?

      summary = Runner.new(config: config).run

      output(summary, options[:format])

      exit_code = summary.passed? || options[:no_fail] ? 0 : 1
      exit(exit_code)
    rescue StandardError => e
      warn(e.message)
      exit(2)
    end

    private

    def output(summary, format)
      case format
      when 'json'
        payload = {
          archived: format_results(summary.archived_gems),
          active: format_results(summary.active_gems),
          unresolved: format_results(summary.unresolved_gems),
          passed: summary.passed?
        }
        puts JSON.pretty_generate(payload)
      else
        puts "obituary - Checking #{summary.results.size} gems for archived repositories..."
        puts ''

        if summary.archived_gems.any?
          puts "\e[31m✗ ARCHIVED:\e[0m"
          summary.archived_gems.each do |result|
            puts "  - #{result.gem_name} (https://github.com/#{result.repository})"
          end
          puts ''
        end

        if summary.unresolved_gems.any?
          puts "\e[33m⚠ UNRESOLVED (repository not found):\e[0m"
          summary.unresolved_gems.each do |result|
            puts "  - #{result.gem_name}"
          end
          puts ''
        end

        ok_count = summary.active_gems.count
        archived_count = summary.archived_gems.count
        unresolved_count = summary.unresolved_gems.count
        puts "\e[32m✓ #{ok_count} gems OK, #{archived_count} archived, #{unresolved_count} unresolved\e[0m"

        if archived_count.positive?
          puts ''
          puts "FAILED: #{archived_count} archived gems detected."
        end
      end
    end

    def format_results(results)
      results.map do |result|
        { gem: result.gem_name, repository: result.repository, archived: result.archived, error: result.error }
      end
    end
  end
end
