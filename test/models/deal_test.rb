require 'test_helper'

class DealTest < ActiveSupport::TestCase
  test 'edit route uses the permalink' do
    deal = Deal.new(permalink: 'limited-time-offer')

    assert_equal '/admin/deals/limited-time-offer/edit',
      Rails.application.routes.url_helpers.edit_admin_deal_path(deal)
  end

  test 'does not allow changing publish time within 24 hours of the scheduled start' do
    deal = create_scheduled_deal(publishes_at: 23.hours.from_now)

    assert_not deal.update(publishes_at: 24.hours.from_now)
    assert_includes deal.errors[:publishes_at],
      "can't be changed within 24 hours of its scheduled start."
  end

  test 'allows changing publish time more than 24 hours before the scheduled start' do
    deal = create_scheduled_deal(publishes_at: 48.hours.from_now)

    assert deal.update(publishes_at: 54.hours.from_now)
  end

  test 'does not allow moving publish time to within 24 hours' do
    deal = create_scheduled_deal(publishes_at: 48.hours.from_now)

    assert_not deal.update(publishes_at: 12.hours.from_now)
    assert_includes deal.errors[:publishes_at],
      "can't be changed within 24 hours of its scheduled start."
  end

  test 'does not allow changing publish time after the deal is published, live, or expired' do
    %w[published live expired].each do |status|
      deal = create_scheduled_deal(publishes_at: 48.hours.from_now, status: status)

      assert_not deal.update(publishes_at: 49.hours.from_now), "Expected #{status} deals to be locked"
      assert_includes deal.errors[:publishes_at],
        "can't be changed once the deal is published or over."
    end
  end

  private def create_scheduled_deal(publishes_at:, status: 'draft')
    Deal.create!(
      title: 'Scheduled deal',
      permalink: "scheduled-deal-#{SecureRandom.hex(4)}",
      description: 'Scheduled deal',
      price: 20,
      discounted_price: 10,
      quantity: 11,
      tax_percentage: 0,
      publishes_at: publishes_at,
      expires_at: publishes_at + 24.hours,
      status: status
    )
  end
end