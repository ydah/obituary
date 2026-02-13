# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

module Obituary
  class RepositoryFinder
    RUBYGEMS_API = 'https://rubygems.org/api/v1/gems'
    GITHUB_REGEX = %r{github\.com[/:]([^/]+)/([^/.]+)}
    REPOSITORY_URL_KEYS = %w[
      source_code_uri
      homepage_uri
      bug_tracker_uri
      changelog_uri
      documentation_uri
      wiki_uri
    ].freeze

    def initialize(config: Obituary.configuration)
      @config = config
      @cache = {}
    end

    def find(gem_name)
      return @cache[gem_name] if @cache.key?(gem_name)

      override = @config.overrides[gem_name]
      if override
        @cache[gem_name] = parse_github_repo(override)
        return @cache[gem_name]
      end

      data = fetch_rubygems(gem_name)
      if data
        repo = find_repo_from_rubygems_data(data)
        return @cache[gem_name] = repo
      end

      @cache[gem_name] = parse_git_source_from_lock(gem_name)
    end

    private

    def fetch_rubygems(gem_name)
      url = URI.join("#{RUBYGEMS_API}/", "#{gem_name}.json")
      response = Net::HTTP.get_response(url)
      return nil unless response.is_a?(Net::HTTPSuccess)

      JSON.parse(response.body)
    rescue JSON::ParserError, URI::InvalidURIError
      nil
    end

    def parse_git_source_from_lock(gem_name)
      lock_path = Bundler.default_lockfile
      return nil unless File.exist?(lock_path)

      content = File.read(lock_path)
      content.split(/\n\n+/).each do |section|
        next unless section.start_with?("GIT\n")

        remote = section.lines.find { |line| line.strip.start_with?('remote:') }
        next unless remote

        repo = parse_github_repo(remote.split(':', 2).last.to_s.strip)
        next unless repo

        gems_section = section.split("\n\n").last
        next unless gems_section

        return repo if gems_section.lines.any? { |line| line.strip.start_with?("#{gem_name} (") }
      end

      nil
    end

    def find_repo_from_rubygems_data(data)
      REPOSITORY_URL_KEYS.each do |key|
        repo = parse_github_repo(data[key])
        return repo if repo
      end

      nil
    end

    def parse_github_repo(url)
      return nil if url.nil? || url.strip.empty?

      match = url.match(GITHUB_REGEX)
      return nil unless match

      owner = match[1]
      repo = match[2]
      "#{owner}/#{repo}"
    end
  end
end
