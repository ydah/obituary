# frozen_string_literal: true

require 'json'
require 'optparse'

module Obituary
  class CLI
    DEFAULT_CONFIG = '.obituary.yml'

    def self.start(argv)
      new.start(argv)
    end

    def start(argv)
      summary = run(argv)
      exit(summary)
    rescue SystemExit
      raise
    rescue StandardError => e
      warn(e.message)
      exit(2)
    end

    def run(argv)
      options = {
        include_transitive: nil,
        config: DEFAULT_CONFIG,
        format: 'text',
        no_fail: false
      }

      parser = OptionParser.new do |opts|
        opts.banner = 'Usage: obituary check [options]'
        opts.on('--include-transitive', 'Include transitive dependencies') { options[:include_transitive] = true }
        opts.on('--config PATH', 'Path to config file') { |value| options[:config] = value }
        opts.on('--format FORMAT', 'Output format: text or json') { |value| options[:format] = value }
        opts.on('--no-fail', 'Always return exit code 0') { options[:no_fail] = true }
      end

      args = argv.dup
      if args.first == 'check'
        args.shift
      end

      parser.parse!(args)

      config = Configuration.load(path: options[:config])
      config.include_transitive = options[:include_transitive] unless options[:include_transitive].nil?

      summary = Runner.new(config: config).run

      output(summary, options[:format])

      summary.passed? || options[:no_fail] ? 0 : 1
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
