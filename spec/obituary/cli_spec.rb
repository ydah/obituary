# frozen_string_literal: true

require 'spec_helper'
require 'stringio'

RSpec.describe 'obituary CLI' do
  before do
    allow(Obituary::Configuration).to receive(:load).and_return(Obituary::Configuration.new)
    allow(Obituary::Runner).to receive_message_chain(:new, :run).and_return(summary)
  end

  let(:summary) do
    Obituary::CheckSummary.new(
      [
        Obituary::Result.new(gem_name: 'alpha', repository: 'owner/alpha', archived: true),
        Obituary::Result.new(gem_name: 'beta', repository: 'owner/beta', archived: false),
        Obituary::Result.new(gem_name: 'gamma', repository: nil, archived: nil)
      ]
    )
  end

  def capture_cli(*args)
    stdout = StringIO.new
    stderr = StringIO.new
    status = nil

    begin
      original_stdout = $stdout
      original_stderr = $stderr
      $stdout = stdout
      $stderr = stderr
      Obituary::CLI.start(args)
    rescue SystemExit => e
      status = e.status
    ensure
      $stdout = original_stdout
      $stderr = original_stderr
    end

    [stdout.string, stderr.string, status]
  end

  it 'outputs text and exits with 1 when archived gems exist' do
    stdout, _stderr, status = capture_cli('check')

    expect(stdout).to include('ARCHIVED')
    expect(status).to eq(1)
  end

  it 'outputs json when format is json' do
    stdout, _stderr, status = capture_cli('check', '--format', 'json')

    expect(stdout).to include('"archived"')
    expect(status).to eq(1)
  end

  it 'returns exit code 0 when --no-fail' do
    _stdout, _stderr, status = capture_cli('check', '--no-fail')

    expect(status).to eq(0)
  end

  it 'overrides include_transitive option' do
    _stdout, _stderr, status = capture_cli('check', '--include-transitive')
    expect(status).to eq(1)
  end
end
