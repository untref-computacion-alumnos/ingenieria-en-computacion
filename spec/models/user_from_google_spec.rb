# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, ".from_google" do
  subject(:found) { described_class.from_google(uid: "google-uid-1", email: "Ana@Gmail.com") }

  context "when the Google account is already linked" do
    let!(:user) { create(:user, email: "other@example.com", google_uid: "google-uid-1") }

    it "finds the user by the Google identifier, not by the email" do
      expect(found).to eq(user)
    end

    it "keeps the password" do
      expect(found.valid_password?("a-long-password")).to be(true)
    end
  end

  context "when a password account has the same email" do
    let!(:user) do
      create(:user, email: "ana@gmail.com", remember_created_at: 1.day.ago,
                    reset_password_token: "pending-token", reset_password_sent_at: 1.hour.ago)
    end

    it "finds it, ignoring the case of the email" do
      expect(found).to eq(user)
    end

    it "stores the Google identifier" do
      expect(found.reload.google_uid).to eq("google-uid-1")
    end

    it "invalidates the old password, whoever chose it" do
      expect(found.reload.valid_password?("a-long-password")).to be(false)
    end

    it "forgets remembered sessions and pending reset links" do
      expect(found.reload).to have_attributes(remember_created_at: nil, reset_password_token: nil,
                                              reset_password_sent_at: nil)
    end

    it "changes the salt, which closes the open sessions" do
      expect { found }.to(change { user.reload.authenticatable_salt })
    end

    it "reports that it has just been linked" do
      expect(found).to be_google_just_linked
    end
  end

  context "when the email belongs to a user linked to another Google account" do
    before { create(:user, email: "ana@gmail.com", google_uid: "another-uid") }

    it "does not hand over the account" do
      expect(found).to be_nil
    end
  end

  context "when nobody has the identifier or the email" do
    it "finds nobody" do
      expect(found).to be_nil
    end

    it "does not create a user" do
      expect { found }.not_to change(described_class, :count)
    end
  end
end
