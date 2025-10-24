# frozen_string_literal: true

require "bundler/setup"
require "contentful_uploader"
require "webmock/rspec"
require "vcr"

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  # Configure VCR
  VCR.configure do |vcr_config|
    vcr_config.cassette_library_dir = "spec/fixtures/vcr_cassettes"
    vcr_config.hook_into :webmock
    vcr_config.configure_rspec_metadata!
  end
end