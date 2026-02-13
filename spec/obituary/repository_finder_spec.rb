# frozen_string_literal: true

require 'spec_helper'
require 'webmock/rspec'

RSpec.describe Obituary::RepositoryFinder do
  subject(:finder) { described_class.new(config: config) }

  let(:config) { Obituary::Configuration.new(overrides: overrides) }
  let(:overrides) { {} }
  let(:api_url) { 'https://rubygems.org/api/v1/gems/sample.json' }

  before do
    stub_request(:get, api_url).to_return(status: 200,
                                          body: {
                                            source_code_uri: source_code,
                                            homepage_uri: homepage,
                                            bug_tracker_uri: nil,
                                            changelog_uri: nil,
                                            documentation_uri: nil,
                                            wiki_uri: nil
                                          }.to_json)
  end

  let(:source_code) { 'https://github.com/owner/repo' }
  let(:homepage) { nil }

  it 'returns override when configured' do
    override_config = Obituary::Configuration.new(overrides: { 'sample' => 'https://github.com/override/repo' })
    override_finder = described_class.new(config: override_config)

    expect(override_finder.find('sample')).to eq('override/repo')
  end

  it 'parses source_code_uri' do
    expect(finder.find('sample')).to eq('owner/repo')
  end

  it 'falls back to homepage_uri' do
    stub_request(:get, api_url).to_return(status: 200,
                                          body: { source_code_uri: nil,
                                                  homepage_uri: 'https://github.com/home/repo' }.to_json)

    expect(finder.find('sample')).to eq('home/repo')
  end

  it 'falls back to changelog_uri when source and homepage are not GitHub URLs' do
    stub_request(:get, api_url).to_return(status: 200,
                                          body: {
                                            source_code_uri: nil,
                                            homepage_uri: 'https://example.com/project',
                                            changelog_uri: 'https://github.com/vcr/vcr/blob/v6.4.0/CHANGELOG.md'
                                          }.to_json)

    expect(finder.find('sample')).to eq('vcr/vcr')
  end

  it 'returns nil for non GitHub URLs' do
    stub_request(:get, api_url).to_return(status: 200,
                                          body: { source_code_uri: 'https://gitlab.com/owner/repo' }.to_json)

    expect(finder.find('sample')).to be_nil
  end

  it 'parses various GitHub URL formats' do
    urls = [
      'https://github.com/owner/repo',
      'https://github.com/owner/repo.git',
      'https://github.com/owner/repo/tree/main',
      'git://github.com/owner/repo.git'
    ]

    urls.each do |url|
      stub_request(:get, api_url).to_return(status: 200, body: { source_code_uri: url }.to_json)
      expect(finder.find('sample')).to eq('owner/repo')
      finder.instance_variable_set(:@cache, {})
    end
  end
end
