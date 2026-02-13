# frozen_string_literal: true

require 'spec_helper'
require 'rspec'

RSpec.describe 'Obituary RSpec matcher' do
  let(:runner) { instance_double(Obituary::Runner) }
  let(:summary) { Obituary::CheckSummary.new([Obituary::Result.new(gem_name: 'alpha', repository: 'owner/alpha', archived: true)]) }

  before do
    allow(Obituary::Runner).to receive(:new).and_return(runner)
    allow(runner).to receive(:run).and_return(summary)
  end

  it 'matches when archived gems exist' do
    expect { :bundle }.to have_archived_gems
  end

  it 'fails when no archived gems' do
    allow(runner).to receive(:run).and_return(Obituary::CheckSummary.new([]))

    expect do
      expect { :bundle }.to have_archived_gems
    end.to raise_error(RSpec::Expectations::ExpectationNotMetError)
  end

  it 'passes include_transitive option' do
    expect(Obituary::Runner).to receive(:new) do |config:|
      expect(config.include_transitive).to be(true)
      runner
    end

    expect { :bundle }.to have_archived_gems(include_transitive: true)
  end
end
