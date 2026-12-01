# frozen_string_literal: true

Given("a Google account with the email {string}") do |email|
  OmniAuth.config.add_mock(:google, uid: "google-uid-1", info: { email: email, email_verified: true })
end

Given("an unconfirmed Google account with the email {string}") do |email|
  OmniAuth.config.add_mock(:google, uid: "google-uid-1", info: { email: email, email_verified: false })
end

Given("a visitor who cancels at Google") do
  OmniAuth.config.mock_auth[:google] = :access_denied
end

When("I continue with Google") do
  visit new_user_session_path
  click_button I18n.t("devise.shared.google_button.label")
end

When("I accept the terms and create my account") do
  check I18n.t("devise.registrations.new.accept_terms")
  click_button I18n.t("users.google_registrations.new.submit")
end

When("I create my account without accepting the terms") do
  click_button I18n.t("users.google_registrations.new.submit")
end

Then("I should see that my password was replaced") do
  expect(page).to have_text(I18n.t("users.omniauth_callbacks.google.linked"))
end

Then("I should see that the email is not confirmed") do
  expect(page).to have_text(I18n.t("users.omniauth_callbacks.google.unverified"))
end

Then("I should see that the Google sign in failed") do
  expect(page).to have_text(I18n.t("users.omniauth_callbacks.failure.message"))
end
