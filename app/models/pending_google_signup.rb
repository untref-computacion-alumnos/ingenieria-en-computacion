# frozen_string_literal: true

class PendingGoogleSignup
  KEY = "google_signup"
  LIFETIME = 10.minutes

  def self.clear(session)
    session.delete(KEY)
  end

  def self.fetch(session)
    data = session[KEY]
    return unless data && data["expires_at"] > Time.current.to_i

    { google_uid: data["uid"], email: data["email"] }
  end

  def self.store(session, uid:, email:)
    session[KEY] = { "uid" => uid, "email" => email, "expires_at" => LIFETIME.from_now.to_i }
  end
end
