# spec/spec_helper.rb
#
# RSpec Configuration
#
# Configures RSpec for weather forecast application testing
# - Database cleaner setup
# - HTTP stubbing (WebMock)
# - FactoryBot integration
# - Coverage reporting

require 'simplecov'
require 'simplecov-console'

# Configure SimpleCov for code coverage
SimpleCov.formatters = [
  SimpleCov::Formatter::HTMLFormatter,
  SimpleCov::Formatter::Console
]

SimpleCov.start 'rails' do
  add_filter '/bin/'
  add_filter '/config/'
  add_filter '/lib/tasks/'
  
  add_group 'Controllers', 'app/controllers'
  add_group 'Models', 'app/models'
  add_group 'Services', 'app/services'
  add_group 'Helpers', 'app/helpers'
  add_group 'Views', 'app/views'
end

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  # This option will default to `:apply_to_host_groups` in RSpec 4 (and will
  # have no way to turn it off -- the option exists for backwards compatibility in RSpec 3).
  # It causes shared context metadata to be inherited by the metadata hash of host
  # groups and examples, rather than triggering implicit auto-inclusion in groups
  # with matching metadata.
  config.shared_context_metadata_behavior = :apply_to_host_groups

  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = 'spec/examples.txt'

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.default_formatter = 'doc' if config.files_to_run.one?

  # Use color in output
  config.color = true
  config.tty = true
end

# Include WebMock for HTTP stubbing
require 'webmock/rspec'
WebMock.disable_net_connect!(allow_localhost: true)