require 'test_helper'

class StoreControllerTest < ActionDispatch::IntegrationTest
  test 'redirects unauthenticated visitors to sign in' do
    get store_path

    assert_redirected_to new_session_path
  end

  test 'allows a verified user to access the store' do
    user = users(:one)
    user.update_column(:verified_at, Time.current)

    post session_path, params: { email_address: user.email_address, password: 'password' }

    assert_redirected_to store_path
    follow_redirect!
    assert_response :success
  end

  test 'shows the two newest expired deals when there are no live deals' do
    create_deal('Expired Deal Oldest', :expired, 3.days.ago.to_date)
    create_deal('Expired Deal Newest', :expired, 1.day.ago.to_date)
    create_deal('Expired Deal Middle', :expired, 2.days.ago.to_date)
    sign_in_user

    get store_path

    assert_response :success
    assert_select 'article.deal-card', count: 2
    assert_select "[data-deal-status='expired']", count: 2
    assert_select 'article.deal-card', text: /Expired Deal Newest/
    assert_select 'article.deal-card', text: /Expired Deal Middle/
    assert_select 'article.deal-card', text: /Expired Deal Oldest/, count: 0
  end

  test 'shows live deals instead of expired deals when live deals exist' do
    create_deal('Expired Deal', :expired, 2.days.ago.to_date)
    create_deal('Live Deal', :live, Date.current)
    sign_in_user

    get store_path

    assert_response :success
    assert_select 'article.deal-card', count: 1
    assert_select "[data-deal-status='live']", count: 1
    assert_select "[data-deal-status='expired']", count: 0
  end

  private def sign_in_user
    user = users(:one)
    user.update_column(:verified_at, Time.current)
    post session_path, params: { email_address: user.email_address, password: 'password' }
  end

  private def create_deal(title, status, publishes_on)
    Deal.create!(
      title: title,
      permalink: title.parameterize,
      status: status,
      publishes_on: publishes_on
    )
  end
end
