class User < ApplicationRecord
  has_secure_password
  has_secure_token :auth_token
  has_many :sessions, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :name, presence: true
  validates :email_address, uniqueness: true, email: true
  validates :password, strong_password: true
end
