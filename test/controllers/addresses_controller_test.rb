require 'test_helper'

class AddressesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @user.update_column(:verified_at, Time.current)
    post session_path, params: { email_address: @user.email_address, password: 'password' }
  end

  test 'new renders the address form' do
    get new_address_path

    assert_response :success
    assert_select "form[action='#{addresses_path}']"
    assert_select "input[name='address[house_no]']"
    assert_select "input[name='address[phone_no]']"
  end

  test 'create saves an address for the signed-in user' do
    assert_difference -> { @user.addresses.count }, 1 do
      post addresses_path, params: { address: address_params.merge(user_id: users(:two).id) }
    end

    address = @user.addresses.order(:created_at).last
    assert_equal 'Home', address.save_as
    assert_equal @user, address.user
    assert_redirected_to user_addresses_path
  end

  test 'creating an address from the cart returns to the cart with the new address selected' do
    post addresses_path, params: { return_to: cart_path, address: address_params }

    created_address = @user.addresses.order(:created_at, :id).last
    assert_redirected_to cart_path(address_id: created_address.id)
    follow_redirect!
    assert_response :success
    assert_select 'input[name="address_id"][value=?][checked]', created_address.id.to_s
  end

  test 'create re-renders the form for invalid address details' do
    assert_no_difference -> { Address.count } do
      post addresses_path, params: { address: address_params.merge(city: '') }
    end

    assert_response :unprocessable_entity
    assert_select '#error_explanation'
  end

  test "update changes the signed-in user's address" do
    address = addresses(:one)
    patch address_path(address), params: { address: address_params.merge(save_as: 'Work') }

    assert_redirected_to user_addresses_path
    assert_equal 'Work', address.reload.save_as
  end

  test "a user cannot edit another user's address" do
    get edit_address_path(addresses(:two))

    assert_response :not_found
  end

  private def address_params
    {
      save_as: 'Home',
      house_no: '12',
      street: 'Main Street',
      city: 'Springfield',
      state: 'State',
      country: 'Country',
      postal_code: '12345',
      phone_no: '5551234567'
    }
  end
end
