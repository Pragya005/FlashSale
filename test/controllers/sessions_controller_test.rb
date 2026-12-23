require 'test_helper'

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = users(:one) }

  test 'new' do
    get new_session_path
    assert_response :success
  end

  test 'create with valid credentials' do
<<<<<<< HEAD
<<<<<<< HEAD
=======
>>>>>>> b44524a (fixed lint and test case)
    @user.update_column(:verified_at, Time.current)

    assert_difference -> { @user.sessions.count }, 1 do
      post session_path, params: { email_address: @user.email_address, password: 'password' }
    end
<<<<<<< HEAD
=======
    post session_path, params: { email_address: @user.email_address, password: 'Password@1234' }
>>>>>>> adea62c (add email_verification feature)
=======
>>>>>>> b44524a (fixed lint and test case)

    session_record = @user.sessions.order(created_at: :desc).first
    assert_nil session_record.remember_me_created_at
    assert_no_match(/expires=/i, session_cookie_header)

    assert_redirected_to store_path
    follow_redirect!
    assert_response :success
  end

  test 'create with remember me keeps the session alive past the inactivity timeout' do
    @user.update_column(:verified_at, Time.current)

    post session_path, params: {
      email_address: @user.email_address,
      password: 'password',
      remember_me: '1'
    }

    assert_redirected_to store_path
    session_record = @user.sessions.order(created_at: :desc).first
    assert_predicate session_record, :remember?
    assert_match(/expires=/i, session_cookie_header)

    stale_updated_at = 16.minutes.ago.change(usec: 0)
    session_record.update_column(:updated_at, stale_updated_at)

    get store_path

    assert_response :success
    assert Session.exists?(session_record.id)
    assert_equal stale_updated_at, session_record.reload.updated_at
  end

  test 'create with invalid credentials' do
    assert_no_difference -> { Session.count } do
      post session_path, params: { email_address: @user.email_address, password: 'wrong' }
    end

    assert_redirected_to new_session_path
    assert_equal 'Wrong email or password.', flash[:alert]
  end

  test 'create with valid credentials for an unverified user requires verification' do
    post session_path, params: { email_address: @user.email_address, password: 'password' }

    assert_redirected_to new_email_verification_path
    assert_equal 'Please verify your email first.', flash[:alert]
    assert_empty @user.sessions
  end

  test 'destroy' do
    @user.update_column(:verified_at, Time.current)
    post session_path, params: { email_address: @user.email_address, password: 'password' }
    session_record = @user.sessions.order(created_at: :desc).first
    delete session_path

    assert_response :see_other
    assert_redirected_to new_session_path
    assert_not Session.exists?(session_record.id)

    get store_path
    assert_redirected_to new_session_path
  end

  private
    def session_cookie_header
      Array(response.headers['Set-Cookie']).find { |header| header.include?('session_id=') } ||
        flunk('session_id cookie was not set')
    end
end
