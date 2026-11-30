# frozen_string_literal: true

class User < ApplicationRecord
  rolify
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable, :omniauthable,
         omniauth_providers: %i[google_oauth2]
  attribute :terms, :boolean
  attribute :google_just_linked, :boolean, default: false
  belongs_to :study_plan, optional: true
  has_many :subject_progresses, dependent: :destroy
  validates :study_plan, presence: true, on: :plan_selection
  validates :terms, acceptance: { allow_nil: false }, on: :create
  before_create :stamp_terms_acceptance
  after_create :assign_default_role

  def self.from_google(uid:, email:)
    find_by(google_uid: uid) ||
      find_by(email: email.downcase, google_uid: nil)&.tap { |user| user.link_google(uid) }
  end

  def link_google(uid)
    update!(google_uid: uid, password: Devise.friendly_token(32), remember_created_at: nil,
            reset_password_token: nil, reset_password_sent_at: nil)
    self.google_just_linked = true
  end

  def status_for(subject)
    progress_statuses[subject.id]
  end

  def progress_statuses
    Hash.new("pending").merge(subject_progresses.pluck(:subject_id, :status).to_h)
  end

  private

  def assign_default_role
    add_role(:student)
  end

  def stamp_terms_acceptance
    self.terms_accepted_at = Time.current if terms
  end
end
