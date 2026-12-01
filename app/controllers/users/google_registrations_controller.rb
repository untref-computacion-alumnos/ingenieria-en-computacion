# frozen_string_literal: true

module Users
  class GoogleRegistrationsController < ApplicationController
    before_action :redirect_signed_in_user
    before_action :require_pending_signup

    def new
      @user = User.new(pending_signup)
    end

    def create
      user = @user = User.new(**pending_signup, password: Devise.friendly_token(32), terms: terms_param)
      return render :new, status: :unprocessable_content unless user.save

      welcome(user, notice: t(".success"))
    end

    private

    def pending_signup
      PendingGoogleSignup.fetch(session)
    end

    def redirect_signed_in_user
      redirect_to root_path if user_signed_in?
    end

    def require_pending_signup
      redirect_to new_user_session_path, alert: t("users.google_registrations.expired") unless pending_signup
    end

    def terms_param
      params.fetch(:user, {}).permit(:terms).fetch(:terms, false)
    end

    def welcome(user, notice:)
      PendingGoogleSignup.clear(session)
      sign_in user
      redirect_to after_sign_in_path_for(user), notice: notice, status: :see_other
    end
  end
end
