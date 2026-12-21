class Session < ApplicationRecord
  INACTIVITY_TIMEOUT = 15.minutes

  belongs_to :user

  def remember?
    remember_me_created_at.present?
  end

  def idle_expired?
    !remember? && updated_at <= INACTIVITY_TIMEOUT.ago
  end
end
