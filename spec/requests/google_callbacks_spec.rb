# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Google callback" do
  def signed_in?
    get root_path
    controller.user_signed_in?
  end

  context "with a linked account" do
    let!(:user) { create(:user, :with_study_plan, google_uid: "google-uid-1") }

    before do
      mock_google(email: user.email)
      continue_with_google
    end

    it "redirects like a password log in" do
      expect(response).to redirect_to(study_plans_path)
    end

    it "welcomes them" do
      expect(flash[:notice]).to eq(I18n.t("users.omniauth_callbacks.google.success"))
    end

    it "signes them in" do
      expect(signed_in?).to be(true)
    end
  end

  context "with a password account that has the same email" do
    before do
      create(:user, email: "ana@gmail.com")
      mock_google
      continue_with_google
    end

    it "warns that the password was replaced" do
      expect(flash[:notice]).to eq(I18n.t("users.omniauth_callbacks.google.linked"))
    end

    it "signs them in" do
      expect(signed_in?).to be(true)
    end
  end

  context "with an unverified email" do
    let!(:user) { create(:user, email: "ana@gmail.com") }

    before do
      mock_google(verified: false)
      continue_with_google
    end

    it "sends them back to log in" do
      expect(response).to redirect_to(new_user_session_path)
    end

    it "explains the reason" do
      expect(flash[:alert]).to eq(I18n.t("users.omniauth_callbacks.google.unverified"))
    end

    it "does not link the account" do
      expect(user.reload.google_uid).to be_nil
    end

    it "does not sign them in" do
      expect(signed_in?).to be(false)
    end
  end

  context "when the email is linked to another Google account" do
    before do
      create(:user, email: "ana@gmail.com", google_uid: "another-uid")
      mock_google
      continue_with_google
    end

    it "sends them back to log in" do
      expect(response).to redirect_to(new_user_session_path)
    end

    it "explains the reason" do
      expect(flash[:alert]).to eq(I18n.t("users.omniauth_callbacks.google.taken"))
    end

    it "does not sign them in" do
      expect(signed_in?).to be(false)
    end
  end

  context "with a new Google account" do
    before { mock_google }

    it "asks them to accept the terms first" do
      continue_with_google
      expect(response).to redirect_to(new_users_google_registration_path)
    end

    it "does not create the account yet" do
      expect { continue_with_google }.not_to change(User, :count)
    end
  end

  context "when the person cancels at Google" do
    before do
      OmniAuth.config.mock_auth[:google] = :access_denied
      continue_with_google
      follow_redirect! while response.location&.include?("/auth/")
    end

    it "sends them back to log in" do
      expect(response).to redirect_to(new_user_session_path)
    end

    it "explains it in spanish" do
      expect(flash[:alert]).to eq(I18n.t("users.omniauth_callbacks.failure.message"))
    end
  end
end
