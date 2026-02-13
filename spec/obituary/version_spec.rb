# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Obituary do
  it 'has a version number' do
    expect(Obituary::VERSION).not_to be_nil
  end
end
