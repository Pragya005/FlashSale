require 'test_helper'

class DealStatusTransitionJobTest < ActiveJob::TestCase
  test 'publishes today deals and expires yesterday live deals at 10 AM India time' do
    zone = Time.find_zone!('Asia/Kolkata')
    today = Date.new(2026, 12, 25)
    scheduled_today = create_deal(publishes_on: today)
    live_yesterday = create_deal(publishes_on: today - 1.day)
    scheduled_today.update_column(:status, 'published')
    live_yesterday.update_column(:status, 'live')

    travel_to zone.local(2026, 12, 25, 9, 59) do
      DealStatusTransitionJob.perform_now
      assert_equal 'published', scheduled_today.reload.status
      assert_equal 'live', live_yesterday.reload.status
    end

    travel_to zone.local(2026, 12, 25, 10) do
      DealStatusTransitionJob.perform_now
      assert_equal 'live', scheduled_today.reload.status
      assert_equal 'expired', live_yesterday.reload.status
    end
  end

  private def create_deal(publishes_on:)
    Deal.create!(
      title: 'Scheduled deal',
      permalink: "scheduled-deal-#{SecureRandom.hex(4)}",
      publishes_on: publishes_on
    )
  end
end
