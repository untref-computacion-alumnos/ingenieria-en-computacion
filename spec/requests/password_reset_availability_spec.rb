# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Password reset availability" do
  context "without a way to send mail" do
    around do |example|
      enabled = Rails.configuration.x.password_reset
      Rails.configuration.x.password_reset = false
      example.run
      Rails.configuration.x.password_reset = enabled
    end

    it "hides the link on the log in page" do
      get new_user_session_path
      assert_select "a[href='#{new_user_password_path}']", count: 0
    end

    it "closes the request page" do
      get new_user_password_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "does not try to send mail" do
      user = create(:user)
      expect { post user_password_path, params: { user: { email: user.email } } }.not_to(change do
        ActionMailer::Base.deliveries.size
      end)
    end

    it "explains why" do
      get new_user_password_path
      expect(flash[:alert]).to eq(I18n.t("users.passwords.unavailable"))
    end
  end
end
