require 'test_helper'

class CartsControllerTest < ActionDispatch::IntegrationTest
  test 'shows the first saved address selected by default' do
    sign_in_user

    get cart_path

    assert_response :success
    assert_select 'input[name="address_id"][value=?][checked]', addresses(:one).id.to_s
    assert_select 'address', text: /MyString/
  end

  test 'allows selecting another address belonging to the signed-in user' do
    sign_in_user
    another_address = addresses(:two)
    another_address.update!(user: users(:one), save_as: 'Work')

    get cart_path, params: { address_id: another_address.id }

    assert_response :success
    assert_select 'input[name="address_id"][value=?][checked]', another_address.id.to_s

    get cart_path

    assert_select 'input[name="address_id"][value=?][checked]', another_address.id.to_s
  end

  test 'prompts the user to add an address when none are saved' do
    addresses(:one).destroy!
    sign_in_user

    get cart_path

    assert_response :success
    assert_select 'a[href=?]', new_address_path(return_to: cart_path), text: 'Add an address'
  end

  test 'removes expired deals and displays only non-expired cart items' do
    sign_in_user
    cart = carts(:one)
    expired_item = cart.line_items.create!(deal: deals(:expired_newest), price: 9.99)
    active_item = cart.line_items.create!(deal: deals(:live), price: 9.99)

    get cart_path

    assert_response :success
    assert_not LineItem.exists?(expired_item.id)
    assert LineItem.exists?(active_item.id)
    assert_select 'div.space-y-4 > article', text: /Live Deal/
    assert_select 'div.space-y-4 > article', text: /Expired Deal Newest/, count: 0
    assert_select '#removed-cart-items article[aria-disabled="true"]', text: /Expired Deal Newest/
  end

  test "does not show or allow deleting another user's cart item" do
    sign_in_user
    carts(:one).line_items.where(deal: deals(:live)).destroy_all
    other_user_item = carts(:two).line_items.create!(deal: deals(:live), price: 9.99)

    get cart_path

    assert_response :success
    assert_select 'div.space-y-4 > article', text: /Live Deal/, count: 0
    assert LineItem.exists?(other_user_item.id)

    delete line_item_path(other_user_item)

    assert_response :not_found
    assert LineItem.exists?(other_user_item.id)
  end

  private def sign_in_user
    user = users(:one)
    user.update_column(:verified_at, Time.current)
    post session_path, params: { email_address: user.email_address, password: 'password' }
  end
end
