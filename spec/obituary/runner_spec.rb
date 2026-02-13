# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Obituary::Runner do
  subject(:runner) { described_class.new(config: config) }

  let(:config) do
    Obituary::Configuration.new(
      include_transitive: false,
      github_token_env: 'GITHUB_TOKEN',
      ignore: ['ignored'],
      overrides: {}
    )
  end

  let(:resolver) { instance_double(Obituary::DependencyResolver) }
  let(:finder) { instance_double(Obituary::RepositoryFinder) }
  let(:checker) { instance_double(Obituary::ArchiveChecker) }

  before do
    stub_const('Obituary::DependencyResolver', Class.new)
    stub_const('Obituary::RepositoryFinder', Class.new)
    stub_const('Obituary::ArchiveChecker', Class.new)

    allow(Obituary::DependencyResolver).to receive(:new).and_return(resolver)
    allow(Obituary::RepositoryFinder).to receive(:new).and_return(finder)
    allow(Obituary::ArchiveChecker).to receive(:new).and_return(checker)

    allow(resolver).to receive(:resolve).and_return(%w[alpha ignored beta])
    allow(finder).to receive(:find).with('alpha').and_return('owner/alpha')
    allow(finder).to receive(:find).with('beta').and_return('owner/beta')
    allow(checker).to receive(:archived?).with('owner/alpha').and_return(false)
    allow(checker).to receive(:archived?).with('owner/beta').and_return(true)
  end

  it 'runs checks and respects ignore list' do
    ENV['GITHUB_TOKEN'] = 'token'

    summary = runner.run

    expect(summary.results.map(&:gem_name)).to match_array(%w[alpha beta])
    expect(summary.archived_gems.map(&:gem_name)).to eq(['beta'])
  ensure
    ENV.delete('GITHUB_TOKEN')
  end

  it 'records errors without halting' do
    ENV['GITHUB_TOKEN'] = 'token'
    allow(finder).to receive(:find).with('alpha').and_raise(StandardError, 'boom')

    summary = runner.run

    error_result = summary.results.find { |result| result.gem_name == 'alpha' }
    expect(error_result.error).to eq('boom')
  ensure
    ENV.delete('GITHUB_TOKEN')
  end

  it 'raises when token missing' do
    ENV.delete('GITHUB_TOKEN')

    expect { runner.run }.to raise_error(Obituary::Error)
  end
end
