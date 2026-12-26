require 'test_helper'
require 'stringio'

class Admin::DealsControllerTest < ActionDispatch::IntegrationTest
  setup do
    admin = users(:three)
    admin.update_columns(role: 'admin', verified_at: Time.current)
    post session_path, params: { email_address: admin.email_address, password: 'password' }
    assert_redirected_to store_path
  end

  test 'publishes a publishable deal' do
    deal = create_deal(publishes_on: Date.current + 3.days, with_images: true)

    patch publish_admin_deal_path(deal)

    assert_redirected_to admin_deal_path(deal)
    assert_equal 'Deal published.', flash[:notice]
    assert deal.reload.published?
  end

  test 'does not publish an incomplete deal and shows the reason' do
    deal = create_deal(publishes_on: Date.current + 3.days)

    patch publish_admin_deal_path(deal)

    assert_redirected_to admin_deal_path(deal)
    assert_includes flash[:alert], 'At least 2 images are required (currently 0).'
    assert deal.reload.draft?
  end

  test 'updates a deal' do
    deal = create_deal(publishes_on: Date.current + 3.days)

    patch admin_deal_path(deal), params: { deal: { title: 'Updated controller test deal' } }

    assert_redirected_to admin_deal_path(deal)
    assert_equal 'Updated controller test deal', deal.reload.title
  end

  test 'deletes a deal' do
    deal = create_deal(publishes_on: Date.current + 3.days)

    assert_difference('Deal.count', -1) do
      delete admin_deal_path(deal)
    end

    assert_redirected_to admin_deals_path
    assert_equal 'Deal deleted.', flash[:notice]
  end

  test 'unpublishes a published deal more than 24 hours before its start' do
    deal = create_deal(publishes_on: Date.current + 3.days, status: 'published', with_images: true)

    patch unpublish_admin_deal_path(deal)

    assert_redirected_to admin_deal_path(deal)
    assert_equal 'Deal unpublished.', flash[:notice]
    assert deal.reload.draft?
  end

  test 'does not unpublish a deal within 24 hours of its scheduled start' do
    deal = create_deal(publishes_on: Date.current, status: 'published', with_images: true)

    patch unpublish_admin_deal_path(deal)

    assert_redirected_to admin_deal_path(deal)
    assert_includes flash[:alert], "can't be unpublished within 24 hours"
    assert deal.reload.published?
  end

  private def create_deal(publishes_on:, status: 'draft', with_images: false)
    deal = Deal.new(
      title: 'Controller test deal',
      permalink: "controller-test-#{SecureRandom.hex(4)}",
      description: 'Controller test deal',
      price: 20,
      discounted_price: 10,
      quantity: 11,
      tax_percentage: 0,
      publishes_on: publishes_on,
      status: status
    )
    attach_valid_images(deal) if with_images
    deal.save!
    deal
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
