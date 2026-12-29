class Cart < ApplicationRecord
  belongs_to :user
  has_many :line_items, dependent: :restrict_with_error
end
