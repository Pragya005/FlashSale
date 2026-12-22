class EmailVerificationsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 5, within: 10.minutes, only: :create

  def new
  end

  def create
    user = User.find_by_email_address(params[:email_address].to_s)
    if user
      if !user.verified?
        user.send_verification_mail
        redirect_to new_session_path, notice: 'Account needs verification, we have sent a link!'
      else
        redirect_to new_session_path, notice: 'Account already verified!! Login in.'
      end
    else
      redirect_to new_user_path, notice: "User doesn't exist! SignUp"
    end
  end

  def show
    user = User.find_by_token_for(:email_verification, params[:token])

    if user
      user.update_column(:verified_at, Time.current)
      redirect_to new_session_path, notice: 'Email verified! Please log in.'
    else
      redirect_to new_email_verification_path, alert: 'Link is invalid or expired.'
    end
  end
end

