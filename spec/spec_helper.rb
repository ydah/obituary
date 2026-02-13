# frozen_string_literal: true

require 'obituary'
require 'obituary/rspec'

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = '.rspec_status'

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.include RSpec::Matchers
  config.include Obituary::RSpec::Matchers

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
