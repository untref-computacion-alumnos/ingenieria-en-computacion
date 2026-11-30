# frozen_string_literal: true

OmniAuth.config.test_mode = true

RSpec.configure do |config|
  config.before { OmniAuth.config.mock_auth.clear }
end
