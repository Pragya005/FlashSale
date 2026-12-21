require 'test_helper'

class PasswordsControllerTest < ActionDispatch::IntegrationTest
  # setup { @user = User.take }

  # test 'new' do
  #   get new_password_path
  #   assert_response :success
  # end

  # test 'edit' do
  #   get edit_password_path(@user.password_reset_token)
  #   assert_response :success
  # end

  # test 'update with non matching passwords' do
  #   token = @user.password_reset_token
  #   assert_no_changes -> { @user.reload.password_digest } do
  #     put password_path(token), params: { password: 'no', password_confirmation: 'match' }
  #     assert_redirected_to edit_password_path(token)
  #   end

  #   follow_redirect!
  #   assert_notice 'Passwords did not match'
  # end

  # private
  #   def assert_notice(text)
  #     assert_select 'div', /#{text}/
  #   end
end
