# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

module Obituary
  class ArchiveChecker
    API_ENDPOINT = 'https://api.github.com/repos'
    WARNING_THRESHOLD = 100
    MAX_REDIRECTS = 5

    def initialize(github_token:)
      @github_token = github_token
    end

    def archived?(owner_repo)
      url = URI.join("#{API_ENDPOINT}/", owner_repo)
      response, moved_to = fetch_response_following_redirects(url)

      warn_if_rate_limit_low(response)

      case response
      when Net::HTTPSuccess
        data = JSON.parse(response.body)
        warn_if_repository_moved(owner_repo, data, moved_to)
        data.fetch('archived', nil)
      when Net::HTTPNotFound
        warn("Repository not found for #{owner_repo}")
        nil
      when Net::HTTPUnauthorized
        raise Obituary::Error, 'GitHub token unauthorized'
      when Net::HTTPForbidden
        raise Obituary::Error, 'GitHub API rate limit exceeded'
      when Net::HTTPRedirection
        if moved_to
          warn("Repository moved for #{owner_repo} -> #{moved_to}")
        else
          warn("GitHub API error for #{owner_repo}: #{response.code}")
        end
        nil
      else
        warn("GitHub API error for #{owner_repo}: #{response.code}")
        nil
      end
    rescue JSON::ParserError
      warn("Unable to parse GitHub response for #{owner_repo}")
      nil
    end

    private

    def fetch_response_following_redirects(initial_url)
      url = initial_url
      moved_to = nil
      response = nil

      MAX_REDIRECTS.times do
        response = request(url)
        return [response, moved_to] unless response.is_a?(Net::HTTPRedirection)

        location = response['Location']
        return [response, moved_to] if location.nil? || location.empty?

        moved_to ||= extract_owner_repo_from_location(location)
        url = URI.join(url.to_s, location)
      end

      [response, moved_to]
    end

    def request(url)
      request = Net::HTTP::Get.new(url)
      request['Authorization'] = "Bearer #{@github_token}"
      request['Accept'] = 'application/vnd.github.v3+json'

      Net::HTTP.start(url.hostname, url.port, use_ssl: true) do |http|
        http.request(request)
      end
    end

    def warn_if_repository_moved(original_owner_repo, data, moved_to)
      resolved_owner_repo = data['full_name'] || moved_to
      return if resolved_owner_repo.nil? || resolved_owner_repo == original_owner_repo

      warn("Repository moved for #{original_owner_repo} -> #{resolved_owner_repo}")
    end

    def extract_owner_repo_from_location(location)
      uri = URI.parse(location)
      match = uri.path.match(%r{\A/repos/([^/]+)/([^/]+)\z})
      return nil unless match

      "#{match[1]}/#{match[2]}"
    rescue URI::InvalidURIError
      nil
    end

    def warn_if_rate_limit_low(response)
      remaining = response['X-RateLimit-Remaining']
      return unless remaining

      remaining_value = remaining.to_i
      return if remaining_value > WARNING_THRESHOLD

      warn("GitHub rate limit low: #{remaining_value} remaining")
    end
  end
end
