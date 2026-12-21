require 'test_helper'

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = User.take }

  test 'new' do
    get new_session_path
    assert_response :success
  end

  test 'create with valid credentials' do
    post session_path, params: { email_address: @user.email_address, password: 'password' }

    assert_redirected_to new_email_verification_path
  end

  test 'create with invalid credentials' do
    post session_path, params: { email_address: @user.email_address, password: 'wrong' }

    assert_redirected_to new_session_path
    assert_nil cookies[:session_id]
  end
end
