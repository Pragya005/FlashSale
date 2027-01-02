class Deal < ApplicationRecord
  MIN_IMAGES = 2
  MAX_IMAGES = 6
  MIN_QUANTITY = 0
  MIN_PUBLISHABLE_QUANTITY = 10
  MAX_QUANTITY = 2_147_483_647
  MIN_PRICE = 0
  MIN_PUBLISH_LEAD_TIME = 24.hours
  PUBLISH_TIME_ZONE = 'Asia/Kolkata'.freeze
  PUBLISH_HOUR = 10
  REQUIRED_FOR_PUBLISHING = %i[title permalink description price discounted_price quantity tax_percentage publishes_on].freeze
  ACCEPTED_IMAGE_TYPES = ['image/jpeg', 'image/png', 'image/gif'].freeze
  MAX_DEALS_PER_DAY = 2
  MIN_TAX_PERCENTAGE = 0
  MAX_TAX_PERCENTAGE = 28
  DEAL_STATUSES = { draft: 'draft', published: 'published', live: 'live', expired: 'expired' }
  enum :status, DEAL_STATUSES

  has_many_attached :images
  has_many :line_items, dependent: :restrict_with_error

  validates :title, :permalink, presence: true
  validates :price, numericality: { greater_than: MIN_PRICE }, if: :price?
  validates :discounted_price, numericality: { greater_than: MIN_PRICE }, if: :discounted_price?
  validates :quantity, numericality: { only_integer: true, in: MIN_QUANTITY..MAX_QUANTITY }, if: :quantity?
  validate :acceptable_images, if: -> { images.attached? }
  validate :images_within_limit
  validates :permalink, uniqueness: true, permalink: true
  validates :discounted_price, comparison: { less_than: :price }, allow_nil: true
  validates :tax_percentage, numericality: { in: MIN_TAX_PERCENTAGE..MAX_TAX_PERCENTAGE }, allow_nil: true
  validate :check_status_change_allowed, on: :update, if: :will_save_change_to_status?
  validate :check_publishes_on_change_allowed, on: :update, if: :will_save_change_to_publishes_on?
  validate :prevent_updates_after_live, on: :update

  before_update :prevent_permalink_update, if: :will_save_change_to_permalink?
  before_save :set_publishable, if: -> { new_record? || draft? || published? }
  before_destroy :prevent_deletion_of_live_and_expired_deals

  def to_param
    permalink.presence || id&.to_s
  end

  def scheduled_publish_at
    scheduled_time_for(publishes_on)
  end

  def scheduled_unpublish_at
    scheduled_time_for(unpublishes_on)
  end

  def unpublishes_on
    publishes_on + 1.day if publishes_on.present?
  end

  def self.transition_scheduled_statuses(at: Time.current)
    local_time = at.in_time_zone(PUBLISH_TIME_ZONE)
    return if local_time.hour < PUBLISH_HOUR

    today = local_time.to_date
    published.where(publishes_on: today).find_each do |deal|
      next if deal.update(status: :live, updated_at: at)
      Rails.logger.error "Deal #{deal.id} transition failed: #{deal.errors.full_messages.to_sentence}"
    end
    live.where('publishes_on < ?', today).find_each do |deal|
      next if deal.update(status: :expired, updated_at: at)
      Rails.logger.error "Deal #{deal.id} transition failed: #{deal.errors.full_messages.to_sentence}"
    end
  end

  def acceptable_images
    return unless images.attached?

    images.each do |image|
      unless ACCEPTED_IMAGE_TYPES.include?(image.content_type)
        errors.add(:image, 'must be a JPEG, PNG, or GIF')
        break
      end
    end
  end

  def images_within_limit
    errors.add(:images, "cannot exceed #{MAX_IMAGES} images.") if images.size > MAX_IMAGES
  end

  def publishability_issues
    issues = REQUIRED_FOR_PUBLISHING.filter_map do |attribute|
      "#{self.class.human_attribute_name(attribute)} is required." if self[attribute].blank?
    end

    image_count = images.size
    if image_count < MIN_IMAGES
      issues << "At least #{MIN_IMAGES} images are required (currently #{image_count})."
    end

    if quantity.present? && quantity <= MIN_PUBLISHABLE_QUANTITY
      issues << "Quantity must be greater than #{MIN_PUBLISHABLE_QUANTITY}."
    end

    if publishes_on.present? && !publish_slot_available?
      issues << "A maximum of #{MAX_DEALS_PER_DAY} publishable deals can be scheduled on the same date."
    end

    if status == 'draft' && scheduled_publish_at.present? && scheduled_publish_at <= MIN_PUBLISH_LEAD_TIME.from_now
      issues << "Publish date must be more than #{MIN_PUBLISH_LEAD_TIME.in_hours.to_i} hours from now."
    end

    issues
  end

  private def prevent_permalink_update
    errors.add(:permalink, 'cannot be changed.')
    throw :abort
  end

  private def prevent_deletion_of_live_and_expired_deals
    if status_in_database.in?(%w[live expired])
      errors.add(:base, 'Live or expired deals cannot be deleted.')
      throw :abort
    end
  end

  private def set_publishable
    issues = publishability_issues
    self.publishable = issues.empty?
    if status == 'published' && !publishable
      issues.each { |issue| errors.add(:base, issue) }
      throw :abort
    end
  end

  private def check_status_change_allowed
    if status == 'published' && status_in_database != 'published' && !scheduled_more_than_min_publish_lead_time_away?
      errors.add(:base, "Deal can't be published within #{MIN_PUBLISH_LEAD_TIME.in_hours.to_i} hours of its scheduled start.")
    elsif status == 'draft' && status_in_database == 'published' && !scheduled_more_than_min_publish_lead_time_away?
      errors.add(:base, "Deal can't be unpublished within #{MIN_PUBLISH_LEAD_TIME.in_hours.to_i} hours of its scheduled start.")
    end
  end

  private def check_publishes_on_change_allowed
    return unless persisted?

    previous_publish_at = scheduled_time_for(publishes_on_in_database)
    if status_in_database == 'published' && previous_publish_at.present? && previous_publish_at <= MIN_PUBLISH_LEAD_TIME.from_now
      errors.add(:publishes_on, "can't be changed once published and going live within #{MIN_PUBLISH_LEAD_TIME.in_hours.to_i} hours.")
    elsif scheduled_publish_at.present? && scheduled_publish_at <= MIN_PUBLISH_LEAD_TIME.from_now
      errors.add(:publishes_on, "can't be set to publish within #{MIN_PUBLISH_LEAD_TIME.in_hours.to_i} hours.")
    end
  end

  private def prevent_updates_after_live
    return unless status_in_database.in?(%w[live expired])

    allowed = ['updated_at']
    if status_in_database == 'live'
      allowed << 'quantity'
      allowed << 'status' if status == 'expired'
    end

    if (changed - allowed).any? || attachment_changes.any?
      errors.add(:base, 'Live or expired deals cannot be modified.')
    end
  end

  private def publish_slot_available?
    Deal.where(status: :published, publishes_on: publishes_on).where.not(id: id).count < MAX_DEALS_PER_DAY
  end

  private def scheduled_more_than_min_publish_lead_time_away?
    scheduled_publish_at.present? && scheduled_publish_at > MIN_PUBLISH_LEAD_TIME.from_now
  end

  private def scheduled_time_for(date)
    date.in_time_zone(PUBLISH_TIME_ZONE).change(hour: PUBLISH_HOUR) if date.present?
  end
end
