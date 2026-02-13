# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Obituary::DependencyResolver do
  subject(:resolver) { described_class.new }

  let(:definition) { instance_double(Bundler::Definition) }
  let(:dependencies) { [instance_double(Bundler::Dependency, name: 'alpha')] }
  let(:specs) { [instance_double(Bundler::LazySpecification, name: 'alpha'), instance_double(Bundler::LazySpecification, name: 'bundler')] }

  before do
    allow(Bundler).to receive(:definition).and_return(definition)
    allow(definition).to receive(:dependencies).and_return(dependencies)
    allow(definition).to receive(:specs).and_return(specs)
  end

  it 'returns direct dependencies when include_transitive is false' do
    expect(resolver.resolve(include_transitive: false)).to eq(['alpha'])
  end

  it 'returns transitive dependencies when include_transitive is true' do
    expect(resolver.resolve(include_transitive: true)).to eq(['alpha'])
  end
end
