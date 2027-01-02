require 'test_helper'

class UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user_params = {
      name: 'New User',
      email_address: 'new-user@example.com',
      password: 'Strong@Pass1!',
      password_confirmation: 'Strong@Pass1!'
    }
  end

  test 'destroy deletes the signed-in user and their sessions' do
    user = users(:three)
    user.update_column(:verified_at, Time.current)
    post session_path, params: { email_address: user.email_address, password: 'password' }
    assert_redirected_to store_path

    assert_difference -> { User.count }, -1 do
      assert_difference -> { Session.count }, -1 do
        delete user_path(user)
      end
    end

    assert_redirected_to new_session_path
    assert_equal 'Your account has been deleted.', flash[:notice]
    assert_not User.exists?(user.id)
  end

  test 'new renders the signup form' do
    get new_user_path

    assert_response :success
    assert_select 'form'
    assert_select "input[name='user[name]']"
    assert_select "input[name='user[email_address]']"
    assert_select "input[name='user[password]']"
    assert_select "input[name='user[password_confirmation]']"
  end

  test 'addresses lists only the signed-in user addresses' do
    user = users(:one)
    user.update_column(:verified_at, Time.current)
    post session_path, params: { email_address: user.email_address, password: 'password' }

    get user_addresses_path

    assert_response :success
    assert_select "a[href='#{edit_address_path(addresses(:one))}']"
    assert_select "a[href='#{edit_address_path(addresses(:two))}']", count: 0
  end

  test 'addresses requires authentication' do
    get user_addresses_path

    assert_redirected_to new_session_path
  end

  test 'create with valid details creates an unverified user and sends a verification email' do
    assert_difference -> { User.count }, 1 do
      assert_no_difference -> { Session.count } do
        assert_enqueued_emails 1 do
          post users_path, params: { user: @user_params }
        end
      end
    end

    user = User.find_by!(email_address: @user_params[:email_address])
    assert_redirected_to new_session_path
    assert_nil user.verified_at
    assert user.verification_sent_at
    assert_equal 'Check your inbox to verify your mail.', flash[:notice]
  end

  test 'create with invalid details re-renders the form with validation errors' do
    invalid_params = @user_params.merge(password: 'weakpass', password_confirmation: 'weakpass')

    assert_no_difference -> { User.count } do
      assert_no_difference -> { Session.count } do
        post users_path, params: { user: invalid_params }
      end
    end

    assert_response :unprocessable_entity
  end

  test 'create with valid JSON details returns the created user' do
    assert_difference -> { User.count }, 1 do
      assert_no_difference -> { Session.count } do
        assert_enqueued_emails 1 do
          post users_path, params: { user: @user_params }, as: :json
        end
      end
    end

    user = User.find_by!(email_address: @user_params[:email_address])
    assert_response :created
    assert_equal user.id, response.parsed_body['id']
    assert_equal user.email_address, response.parsed_body['email_address']
    assert_equal user.role, response.parsed_body['role']
  end

  test 'create with invalid JSON details returns validation errors' do
    invalid_params = @user_params.merge(email_address: 'not-an-email')

    assert_no_difference -> { User.count } do
      assert_no_difference -> { Session.count } do
        post users_path, params: { user: invalid_params }, as: :json
      end
    end

    assert_response :unprocessable_entity
    assert_includes response.parsed_body['errors'].join(' '), 'valid email address'
  end
end
