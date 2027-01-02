class User < ApplicationRecord
  EMAIL_VERIFICATION_LINK_EXPIRY = 24.hours
  ROLES = { admin: 'admin', customer: 'customer' }

  has_secure_password
  has_secure_token :auth_token
  enum :role, ROLES
  has_many :sessions, dependent: :destroy
  has_many :addresses, dependent: :destroy
  has_one :cart, dependent: :destroy
  generates_token_for :email_verification, expires_in: EMAIL_VERIFICATION_LINK_EXPIRY do
    [email_address, verified_at]
  end
  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :name, presence: true
  validates :email_address, uniqueness: true, email: true
  validates :password, strong_password: true

  def verified?
    verified_at.present?
  end

  def send_verification_mail
    UsersMailer.verify_mail(self).deliver_later
    update_column(:verification_sent_at, Time.current)
  end
end
