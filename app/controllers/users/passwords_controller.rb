# frozen_string_literal: true

module Users
  class PasswordsController < Devise::PasswordsController
    before_action :require_password_reset

    private

    def require_password_reset
      return if Rails.configuration.x.password_reset

      redirect_to new_user_session_path, alert: t("users.passwords.unavailable")
    end
  end
end
