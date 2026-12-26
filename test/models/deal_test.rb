require 'test_helper'
require 'stringio'

class DealTest < ActiveSupport::TestCase
  test 'edit route uses the permalink' do
    deal = Deal.new(permalink: 'limited-time-offer')

    assert_equal '/admin/deals/limited-time-offer/edit',
      Rails.application.routes.url_helpers.edit_admin_deal_path(deal)
  end

  test 'does not allow changing publish date within 24 hours of the scheduled start' do
    zone = Time.find_zone!('Asia/Kolkata')
    travel_to zone.local(2026, 12, 24, 12) do
      deal = create_scheduled_deal(publishes_on: Date.new(2026, 12, 24))

      assert_not deal.update(publishes_on: Date.new(2026, 12, 25))
      assert_includes deal.errors[:publishes_on],
        "can't be set to publish within 24 hours."
    end
  end

  test 'allows changing publish date more than 24 hours before the scheduled start' do
    deal = create_scheduled_deal(publishes_on: Date.current + 3.days)

    assert deal.update(publishes_on: Date.current + 4.days)
  end

  test 'does not allow moving publish date to within 24 hours' do
    deal = create_scheduled_deal(publishes_on: Date.current + 3.days)

    assert_not deal.update(publishes_on: Date.current)
    assert_includes deal.errors[:publishes_on],
      "can't be set to publish within 24 hours."
  end

  test 'rejects a published deal edit that makes it unpublishable' do
    deal = create_scheduled_deal(publishes_on: Date.current + 3.days)
    attach_valid_images(deal)
    assert deal.update(status: :published)

    assert_not deal.update(description: nil)
    assert_includes deal.errors[:base], 'Description is required.'
    assert_equal 'Scheduled deal', deal.reload.description
    assert deal.reload.published?
    assert deal.reload.publishable?
  end

  test 'recalculates publishable for a valid published deal edit' do
    deal = create_scheduled_deal(publishes_on: Date.current + 3.days)
    attach_valid_images(deal)
    assert deal.update(status: :published)
    deal.update_column(:publishable, false)
    deal.reload

    travel_to(deal.scheduled_publish_at - 12.hours) do
      assert deal.update(title: 'Updated scheduled deal')
      assert deal.reload.publishable?
    end
  end

  test 'does not allow live or expired deals to be modified' do
    %w[live expired].each do |status|
      deal = create_scheduled_deal(publishes_on: Date.current + 3.days)
      deal.update_column(:status, status)

      assert_not deal.update(title: 'Updated deal')
      assert_includes deal.errors[:base], 'Live or expired deals cannot be modified.'
      assert_equal status, deal.reload.status
    end
  end

  test 'derives the scheduled publish and unpublish instants in India time' do
    deal = create_scheduled_deal(publishes_on: Date.new(2026, 12, 25))

    assert_equal Time.find_zone!('Asia/Kolkata').local(2026, 12, 25, 10), deal.scheduled_publish_at
    assert_equal Time.find_zone!('Asia/Kolkata').local(2026, 12, 26, 10), deal.scheduled_unpublish_at
  end

  private def create_scheduled_deal(publishes_on:)
    Deal.create!(
      title: 'Scheduled deal',
      permalink: "scheduled-deal-#{SecureRandom.hex(4)}",
      description: 'Scheduled deal',
      price: 20,
      discounted_price: 10,
      quantity: 11,
      tax_percentage: 0,
      publishes_on: publishes_on
    )
  end

  private def attach_valid_images(deal)
    2.times do |index|
      deal.images.attach(
        io: StringIO.new("image #{index}"),
        filename: "deal-#{index}.png",
        content_type: 'image/png'
      )
    end
  end
end
