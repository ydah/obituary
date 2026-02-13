# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Obituary::CheckSummary do
  let(:archived) { Obituary::Result.new(gem_name: 'a', repository: 'a/repo', archived: true) }
  let(:active) { Obituary::Result.new(gem_name: 'b', repository: 'b/repo', archived: false) }
  let(:unresolved) { Obituary::Result.new(gem_name: 'c', repository: nil, archived: nil) }

  subject(:summary) { described_class.new([archived, active, unresolved]) }

  it 'filters archived gems' do
    expect(summary.archived_gems).to eq([archived])
  end

  it 'filters active gems' do
    expect(summary.active_gems).to eq([active])
  end

  it 'filters unresolved gems' do
    expect(summary.unresolved_gems).to eq([unresolved])
  end

  it 'reports pass when no archived gems' do
    no_archived = described_class.new([active, unresolved])
    expect(no_archived.passed?).to be(true)
  end
end
