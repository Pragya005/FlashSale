require "test_helper"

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
    assert_select 'a[href=?]', new_address_path, text: 'Add an address'
  end

  private def sign_in_user
    user = users(:one)
    user.update_column(:verified_at, Time.current)
    post session_path, params: { email_address: user.email_address, password: 'password' }
  end
end
