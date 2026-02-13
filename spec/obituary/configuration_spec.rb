# frozen_string_literal: true

require 'spec_helper'
require 'fileutils'
require 'yaml'

RSpec.describe Obituary::Configuration do
  let(:tmp_path) { File.join(Dir.pwd, 'spec/fixtures/obituary.yml') }

  before do
    FileUtils.mkdir_p(File.dirname(tmp_path))
  end

  after do
    FileUtils.rm_f(tmp_path)
  end

  it 'uses defaults when file is missing' do
    config = described_class.load(path: 'missing.yml')

    expect(config.include_transitive).to be(false)
    expect(config.github_token_env).to eq('GITHUB_TOKEN')
    expect(config.ignore).to eq([])
    expect(config.overrides).to eq({})
  end

  it 'loads configuration from yaml' do
    File.write(
      tmp_path,
      {
        'include_transitive' => true,
        'github_token_env' => 'CUSTOM_TOKEN',
        'ignore' => ['foo'],
        'overrides' => { 'foo' => 'https://github.com/owner/repo' }
      }.to_yaml
    )

    config = described_class.load(path: tmp_path)

    expect(config.include_transitive).to be(true)
    expect(config.github_token_env).to eq('CUSTOM_TOKEN')
    expect(config.ignore).to eq(['foo'])
    expect(config.overrides).to eq({ 'foo' => 'https://github.com/owner/repo' })
  end

  it 'supports configure DSL' do
    config = described_class.new

    Obituary.configure do |cfg|
      cfg.include_transitive = true
      cfg.github_token_env = 'ALT'
      cfg.ignore = ['bar']
      cfg.overrides = { 'bar' => 'https://github.com/owner/bar' }
    end

    configured = Obituary.configuration
    expect(configured.include_transitive).to be(true)
    expect(configured.github_token_env).to eq('ALT')
    expect(configured.ignore).to eq(['bar'])
    expect(configured.overrides).to eq({ 'bar' => 'https://github.com/owner/bar' })
  ensure
    Obituary.instance_variable_set(:@configuration, config)
  end
end
