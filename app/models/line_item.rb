class LineItem < ApplicationRecord
  belongs_to :cart
  belongs_to :deal
  delegate :expired?, to: :deal
  validates :deal_id, uniqueness: { scope: :cart_id, message: 'is already added to cart' }
end
