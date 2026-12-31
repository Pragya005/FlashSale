class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: t('try_again_later') }
  before_action :authenticate_user, only: :create
  def new
  end

  def create
    start_new_session_for @user, remember: params[:remember_me] == '1'
    redirect_to after_authentication_url
  end

  def destroy
    terminate_session
    redirect_to new_session_path, status: :see_other
  end

  private def authenticate_user
    @user = User.authenticate_by(email_address: params[:email_address].to_s, password: params[:password].to_s)
    if @user.nil?
      redirect_to new_session_path, alert: t('.incorrect_mail')
    elsif !@user.verified?
      redirect_to new_email_verification_path, alert: t('.verify')
    end
  end
end
