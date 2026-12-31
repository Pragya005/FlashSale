require 'test_helper'

class StoreControllerTest < ActionDispatch::IntegrationTest
  test 'should get index' do
    user = users(:one)
    post session_path, params: { email_address: user.email_address, password: 'password' }
    get store_url
    assert_response :success
  end
end
