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
    deals(:live).delete
    sign_in_user

    get store_path

    assert_response :success
    assert_select '.deal-card', count: 2
    assert_select '.deal-card span', text: 'Expired', count: 2
    assert_select '.deal-card', text: /Expired Deal Newest/
    assert_select '.deal-card', text: /Expired Deal Middle/
    assert_select '.deal-card', text: /Expired Deal Oldest/, count: 0
    assert_select '.deal-card button', text: 'Add to Cart', count: 0
  end

  test 'shows live deals instead of expired deals when live deals exist' do
    sign_in_user

    get store_path

    assert_response :success
    assert_select '.deal-card', count: 1
    assert_select '.deal-card', text: /Live Deal/
    assert_select '.deal-card span', text: 'Expired', count: 0
    assert_select '.deal-card button', text: 'Add to Cart', count: 1
  end

  test 'shows a view cart link when a live deal is already in the cart' do
    sign_in_user
    carts(:one).line_items.create!(deal: deals(:live), price: 1)

    get store_path

    assert_response :success
    assert_select '.deal-card a[href=?]', cart_path, text: 'View Cart'
    assert_select '.deal-card button', text: 'Add to Cart', count: 0
  end

  private def sign_in_user
    user = users(:one)
    user.update_column(:verified_at, Time.current)
    post session_path, params: { email_address: user.email_address, password: 'password' }
  end
end
