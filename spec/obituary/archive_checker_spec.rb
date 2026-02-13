# frozen_string_literal: true

require 'spec_helper'
require 'webmock/rspec'

RSpec.describe Obituary::ArchiveChecker do
  subject(:checker) { described_class.new(github_token: 'token') }

  let(:repo_url) { 'https://api.github.com/repos/owner/repo' }
  let(:moved_repo_url) { 'https://api.github.com/repositories/123456' }

  it 'returns true when archived' do
    stub_request(:get, repo_url)
      .to_return(status: 200, body: { archived: true }.to_json, headers: { 'X-RateLimit-Remaining' => '500' })

    expect(checker.archived?('owner/repo')).to be(true)
  end

  it 'returns false when active' do
    stub_request(:get, repo_url)
      .to_return(status: 200, body: { archived: false }.to_json, headers: { 'X-RateLimit-Remaining' => '500' })

    expect(checker.archived?('owner/repo')).to be(false)
  end

  it 'returns nil when 404' do
    stub_request(:get, repo_url)
      .to_return(status: 404, body: '{}', headers: { 'X-RateLimit-Remaining' => '500' })

    expect(checker.archived?('owner/repo')).to be_nil
  end

  it 'raises when unauthorized' do
    stub_request(:get, repo_url)
      .to_return(status: 401, body: '{}')

    expect { checker.archived?('owner/repo') }.to raise_error(Obituary::Error)
  end

  it 'raises when rate limited' do
    stub_request(:get, repo_url)
      .to_return(status: 403, body: '{}')

    expect { checker.archived?('owner/repo') }.to raise_error(Obituary::Error)
  end

  it 'follows redirects for moved repositories' do
    stub_request(:get, repo_url)
      .to_return(status: 301, body: '{}', headers: { 'Location' => moved_repo_url, 'X-RateLimit-Remaining' => '500' })

    stub_request(:get, moved_repo_url)
      .to_return(status: 200, body: { archived: false, full_name: 'new-owner/new-repo' }.to_json,
                 headers: { 'X-RateLimit-Remaining' => '500' })

    result = nil
    expect { result = checker.archived?('owner/repo') }
      .to output(/Repository moved for owner\/repo -> new-owner\/new-repo/).to_stderr
    expect(result).to be(false)
  end
end
