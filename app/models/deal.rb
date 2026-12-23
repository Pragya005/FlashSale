class Deal < ApplicationRecord
  PERMALINK_FORMAT = /\A[A-Za-z0-9]+(?:-[A-Za-z0-9]+){2,}\z/
  has_many_attached :images
  validates :title, :permalink, :description, :price, :discounted_price, :quantity, :publishes_at, presence: true
  validates :price, numericality: { greater_than: 0, if: -> { price.present? } }
  validate :acceptable_images
  validates :permalink, uniqueness: true, format: { with: PERMALINK_FORMAT }
  validate :discount_price_less_than_price

  def acceptable_images
    return unless images.attached?

    acceptable_types = ['image/jpeg', 'image/png', 'image/gif']
    images.each do |image|
      unless acceptable_types.include?(image.content_type)
        errors.add(:image, 'must be a JPEG, PNG, or GIF')
        break
      end
    end
  end

  def discount_price_less_than_price
    if price.present? && discount_price.present? && price < discount_price
      errors.add(:discount_price, 'discount price cannot be more than price')
    end
  end
end
