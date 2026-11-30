# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Google sign in button" do
  %i[new_user_session_path new_user_registration_path].each do |page_path|
    describe "on #{page_path}" do
      it "posts to the Google authorization path, without Turbo" do
        get public_send(page_path)
        action = user_google_oauth2_omniauth_authorize_path
        assert_select "form[action='#{action}'][method='post'][data-turbo='false']" do
          assert_select "button", text: I18n.t("devise.shared.google_button.label")
        end
      end

      context "without Google credentias" do
        around do |example|
          enabled = Rails.configuration.x.google_sign_in
          Rails.configuration.x.google_sign_in = false
          example.run
          Rails.configuration.x.google_sign_in = enabled
        end

        it "hides the button" do
          get public_send(page_path)
          assert_select "button", text: I18n.t("devise.shared.google_button.label"), count: 0
        end
      end
    end
  end
end
