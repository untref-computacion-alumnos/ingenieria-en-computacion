# frozen_string_literal: true

OmniAuth.config.test_mode = true

Before { OmniAuth.config.mock_auth.delete(:google) }
