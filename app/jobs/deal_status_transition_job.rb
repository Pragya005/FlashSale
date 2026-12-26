class DealStatusTransitionJob < ApplicationJob
  def perform
    Deal.transition_scheduled_statuses
  end
end
