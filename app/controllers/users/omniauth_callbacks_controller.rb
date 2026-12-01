# frozen_string_literal: true

module Users
  class OmniauthCallbacksController < Devise::OmniauthCallbacksController
    def self.identity_from(auth)
      info = auth.info
      email = info.email
      { uid: auth.uid, email: email } if email && info.email_verified
    end

    def failure
      reject(t(".message"))
    end

    def google
      identity = self.class.identity_from(request.env["omniauth.auth"])
      return reject(t(".unverified")) unless identity

      user = User.from_google(**identity)
      return log_in(user, linked: t(".linked"), success: t(".success")) if user

      sign_up(**identity, taken: t(".taken"))
    end

    private

    def log_in(user, linked:, success:)
      flash[:notice] = user.google_just_linked? ? linked : success
      sign_in_and_redirect user, event: :authentication
    end

    def reject(message)
      redirect_to new_user_session_path, alert: message
    end

    def sign_up(uid:, email:, taken:)
      return reject(taken) if User.exists?(email: email.downcase)

      PendingGoogleSignup.store(session, uid: uid, email: email)
      redirect_to new_users_google_registration_path
    end
  end
end
