# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Users::GoogleRegistrations" do
  include ActiveSupport::Testing::TimeHelpers

  def start_google_signup
    mock_google
    continue_with_google
  end

  def accept_terms(value = "1")
    post users_google_registration_path, params: { user: { terms: value } }
  end

  describe "GET /users/google_registration/new" do
    context "when coming from Google" do
      before do
        start_google_signup
        get new_users_google_registration_path
      end

      it "shows which email will be used" do
        assert_select "main", text: /ana@gmail\.com/
      end

      it "asks to accept the terms" do
        assert_select "form[action='#{users_google_registration_path}']" do
          assert_select "input[type='checkbox'][name='user[terms]'][required]"
        end
      end

      it "links the terms" do
        assert_select "main a[href='#{terms_path}']"
      end

      it "links the privacy notice" do
        assert_select "main a[href='#{privacy_path}']"
      end
    end

    it "sends a visitor who did not come from Google to log in" do
      get new_users_google_registration_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "sends a signed-in user away" do
      sign_in create(:user)
      get new_users_google_registration_path
      expect(response).to redirect_to(root_path)
    end
  end

  describe "posT /users/google_registration" do
    context "when the terms are accepted" do
      before { start_google_signup }

      it "creates the account" do
        expect { accept_terms }.to change(User, :count).by(1)
      end

      it "stores the Google identity and the acceptance" do
        accept_terms
        expect(User.last).to have_attributes(email: "ana@gmail.com", google_uid: "google-uid-1",
                                             terms_accepted_at: be_present)
      end

      it "gives the student role" do
        accept_terms
        expect(User.last).to have_role(:student)
      end

      it "asks for their plan" do
        accept_terms
        expect(response).to redirect_to(edit_users_study_plan_path)
      end

      it "cannot be repeated after logging out" do
        accept_terms
        delete destroy_user_session_path
        expect { accept_terms }.not_to change(User, :count)
      end
    end

    context "when the terms are not accepted" do
      before { start_google_signup }

      it "creates nothing" do
        expect { accept_terms("0") }.not_to change(User, :count)
      end

      it "responds with an error status" do
        accept_terms("0")
        expect(response).to have_http_status(:unprocessable_content)
      end

      it "shows the error" do
        accept_terms("0")
        expect(response.body).to include(I18n.t("errors.messages.accepted"))
      end

      it "rejects a request without the field" do
        expect { post users_google_registration_path }.not_to change(User, :count)
      end
    end

    it "ignores an email sent by the browser" do
      start_google_signup
      post users_google_registration_path, params: { user: { terms: "1", email: "evil@example.com" } }
      expect(User.last.email).to eq("ana@gmail.com")
    end

    it "expires after ten minutes" do
      start_google_signup
      travel_to(11.minutes.from_now) { expect { accept_terms }.not_to change(User, :count) }
    end

    it "refuses a request that did not come from Google" do
      accept_terms
      expect(response).to redirect_to(new_user_session_path)
    end
  end
end
