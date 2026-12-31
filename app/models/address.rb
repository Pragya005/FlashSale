class Address < ApplicationRecord
  PHONE_REGEX = /\A\+?[1-9]\d{6,14}\z/

  belongs_to :user

  normalizes :phone_no, :alternate_phone_no, with: ->(value) { value.gsub(/[\s\-()]/, '') }
  validates :house_no, :city, :state, :country, :postal_code, :save_as, :phone_no, presence: true, length: { maximum: 20 }
  validates :phone_no, presence: true, format: { with: PHONE_REGEX }, if: -> { phone_no.present? }
  validates :alternate_phone_no, format: { with: PHONE_REGEX }, allow_blank: true
end
