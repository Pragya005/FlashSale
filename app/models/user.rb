class User < ApplicationRecord
  has_secure_password
  enum :role, { admin: 'admin', customer: 'customer' }
  has_secure_token :auth_token
  has_many :sessions, dependent: :destroy
  generates_token_for :email_verification, expires_in: 24.hours do
    email_address
  end

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :name, presence: true
  validates :email_address, uniqueness: true, email: true
  validates :password, strong_password: true
end
