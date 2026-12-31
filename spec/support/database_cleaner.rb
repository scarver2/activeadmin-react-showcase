# spec/support/database_cleaner.rb
# frozen_string_literal: true

require "database_cleaner/active_record"

RSpec.configure do |config|
  config.before(:suite) { DatabaseCleaner.clean_with(:truncation) }

  config.around do |example|
    if example.metadata[:type] == :request && !example.metadata.key?(:database_cleaner)
      # Rails releases the request lease between HTTP calls. Its fixture transaction
      # pins the connection so the next request can still see uncommitted records.
      self.use_transactional_tests = true
      example.run
    else
      DatabaseCleaner.strategy = example.metadata.fetch(:database_cleaner, :transaction)
      DatabaseCleaner.cleaning { example.run }
    end
  end
end
