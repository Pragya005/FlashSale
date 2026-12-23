require 'test_helper'

class EmailVerificationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
  end

  test 'new renders the verification request form' do
    get new_email_verification_path

    assert_response :success
    assert_select 'form[action=?]', email_verifications_path
    assert_select 'input[name=email_address]'
  end

  test 'create sends a verification email for an unverified user' do
    assert_enqueued_email_with UsersMailer, :verify_mail, args: [@user] do
      post email_verifications_path, params: { email_address: @user.email_address }
    end

    assert_redirected_to new_session_path
    assert_equal 'Account needs verification, we have sent a link!', flash[:notice]
    assert @user.reload.verification_sent_at
  end

  test 'create does not send another email for a verified user' do
    @user.update_column(:verified_at, Time.current)

    assert_no_enqueued_emails do
      post email_verifications_path, params: { email_address: @user.email_address }
    end

    assert_redirected_to new_session_path
    assert_equal 'Account already verified!! Login in.', flash[:notice]
  end

  test 'create with an unknown email redirects to signup without sending mail' do
    assert_no_enqueued_emails do
      post email_verifications_path, params: { email_address: 'missing-user@example.com' }
    end

    assert_redirected_to new_user_path
    assert_equal 'User does not exist. Sign Up to continue.', flash[:notice]
  end

  test 'show verifies the user with a valid token' do
    token = @user.generate_token_for(:email_verification)

    get email_verification_path(token)

    assert_redirected_to new_session_path
    assert @user.reload.verified?
    assert_equal 'Email verified! Please log in.', flash[:notice]
  end

  test 'show rejects an invalid token' do
    get email_verification_path('invalid-token')

    assert_redirected_to new_email_verification_path
    assert_equal 'Link is invalid or expired.', flash[:alert]
  end
end
