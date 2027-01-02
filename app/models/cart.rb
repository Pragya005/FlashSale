class Cart < ApplicationRecord
  belongs_to :user
  has_many :line_items, dependent: :restrict_with_error

  def remove_expired_deals!
    line_items.includes(:deal).select(&:expired?).select(&:destroy)
  end
end
