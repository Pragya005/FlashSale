class Deal < ApplicationRecord
  PERMALINK_FORMAT = /\A[A-Za-z0-9]+(?:-[A-Za-z0-9]+){2,}\z/.freeze
  MIN_IMAGES = 2
  MIN_QUANTITY = 10
  REQUIRED_FOR_PUBLISHING = %i[title permalink description price discounted_price quantity tax_percentage publishes_at].freeze
  ACCEPTED_IMAGE_TYPES = ['image/jpeg', 'image/png', 'image/gif']
  MAX_DEALS_PER_DAY = 2
  MIN_TAX_PERCENTAGE = 0
  MAX_TAX_PERCENTAGE = 28
  enum :status, { draft: 'draft', published: 'published', live: 'live', expired: 'expired' }
  
  has_many_attached :images
  validates :title, :permalink, presence: true
  validates :price, numericality: { greater_than: 0, if: -> { price.present? } }
  validate :acceptable_images, if: ->{ images.attached? }
  validates :permalink, uniqueness: true, format: { with: PERMALINK_FORMAT }
  validates :discounted_price, comparison: { less_than: :price }
  validates :tax_percentage, numericality: { in: MIN_TAX_PERCENTAGE..MAX_TAX_PERCENTAGE }, allow_nil: true
  validates :publishes_at, presence: { message: 'Cannot define expiry without publishing date.' }, if: ->{ expires_at.present? }
  validate :expiry?, if: ->{ publishes_at.present? && expires_at.present? }
  validate :publishes_at_change_allowed, if: :will_save_change_to_publishes_at?

  before_validation :set_expiry, if: ->{ publishes_at.present? && expires_at.blank? }
  before_save :set_publishable

  def to_param
    permalink.presence || id&.to_s
  end

  def expiry?
    if expires_at <= publishes_at
      errors.add(:expires_at, 'Expiry must be greater than publish time.')
    elsif expires_at > publishes_at + 24.hours
      errors.add(:expires_at, 'Deal must expire within 24 hours of its publish')
    end
  end

  def acceptable_images
    return unless images.attached?
 
    images.each do |image|
      unless ACCEPTABLE_IMAGE_TYPES.include?(image.content_type)
        errors.add(:image, 'must be a JPEG, PNG, or GIF')
        break
      end
    end
  end

  def meets_publishing_criteria?
    publishability_issues.empty?
  end

  def publishability_issues
    issues = REQUIRED_FOR_PUBLISHING.filter_map do |attribute|
      "#{self.class.human_attribute_name(attribute)} is required." if self[attribute].blank?
    end

    image_count = images.size
    if image_count < MIN_IMAGES
      issues << "At least #{MIN_IMAGES} images are required (currently #{image_count})."
    end

    if quantity.present? && quantity <= MIN_QUANTITY
      issues << "Quantity must be greater than #{MIN_QUANTITY}."
    end

    if publishes_at.present? && !publish_slot_available?
      issues << "A maximum of #{MAX_DEALS_PER_DAY} publishable deals can be scheduled on the same date."
    end

    issues
  end

  private def set_expiry
    self.expires_at = publishes_at + 24.hours
  end

  private def set_publishable
    self.publishable = meets_publishing_criteria?
  end

  private def publishes_at_change_allowed
    return unless persisted?

    previous_publishes_at = publishes_at_in_database
    if status_in_database.in?(%w[published live expired]) ||
        (previous_publishes_at.present? && previous_publishes_at <= Time.current) ||
        (expires_at_in_database.present? && expires_at_in_database <= Time.current)
      errors.add(:publishes_at, "can't be changed once the deal is published or over.")
    elsif previous_publishes_at.present? &&
        (previous_publishes_at <= 24.hours.from_now ||
          (publishes_at.present? && publishes_at <= 24.hours.from_now))
      errors.add(:publishes_at, "can't be changed within 24 hours of its scheduled start.")
    end
  end

  private def publish_slot_available?
    Deal.where(publishable: true, publishes_at: publishes_at.all_day).where.not(id: id).count < MAX_DEALS_PER_DAY
  end
end
