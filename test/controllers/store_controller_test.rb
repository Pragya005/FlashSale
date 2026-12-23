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
end
