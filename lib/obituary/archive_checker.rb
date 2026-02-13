# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

module Obituary
  class ArchiveChecker
    API_ENDPOINT = 'https://api.github.com/repos'
    WARNING_THRESHOLD = 100

    def initialize(github_token:)
      @github_token = github_token
    end

    def archived?(owner_repo)
      url = URI.join("#{API_ENDPOINT}/", owner_repo)
      request = Net::HTTP::Get.new(url)
      request['Authorization'] = "Bearer #{@github_token}"
      request['Accept'] = 'application/vnd.github.v3+json'

      response = Net::HTTP.start(url.hostname, url.port, use_ssl: true) do |http|
        http.request(request)
      end

      warn_if_rate_limit_low(response)

      case response
      when Net::HTTPSuccess
        data = JSON.parse(response.body)
        data.fetch('archived', nil)
      when Net::HTTPNotFound
        warn("Repository not found for #{owner_repo}")
        nil
      when Net::HTTPUnauthorized
        raise Obituary::Error, 'GitHub token unauthorized'
      when Net::HTTPForbidden
        raise Obituary::Error, 'GitHub API rate limit exceeded'
      else
        warn("GitHub API error for #{owner_repo}: #{response.code}")
        nil
      end
    rescue JSON::ParserError
      warn("Unable to parse GitHub response for #{owner_repo}")
      nil
    end

    private

    def warn_if_rate_limit_low(response)
      remaining = response['X-RateLimit-Remaining']
      return unless remaining

      remaining_value = remaining.to_i
      return if remaining_value > WARNING_THRESHOLD

      warn("GitHub rate limit low: #{remaining_value} remaining")
    end
  end
end
