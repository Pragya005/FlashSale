class Address < ApplicationRecord
  belongs_to :user

  validates :house_no, :city, :state, :country, :postal_code, :save_as, :phone_no, presence: true, length: { maximum: 20 }
end
