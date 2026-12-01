# frozen_string_literal: true

module GoogleAuthHelpers
  def mock_google(email: "ana@gmail.com", uid: "google-uid-1", verified: true)
    OmniAuth.config.mock_auth[:google] =
      OmniAuth::AuthHash.new(provider: "google", uid: uid, info: { email: email, email_verified: verified })
  end

  def continue_with_google
    post user_google_omniauth_authorize_path
    follow_redirect!
  end
end

RSpec.configure do |config|
  config.include GoogleAuthHelpers, type: :request
end
