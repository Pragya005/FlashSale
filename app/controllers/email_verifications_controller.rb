class EmailVerificationsController < ApplicationController
  include SetUser
  allow_unauthenticated_access
  rate_limit to: 5, within: 10.minutes, only: :create
  before_action :set_user, only: :create
  def new
  end

  def create
    if !@user.verified?
      @user.send_verification_mail
      redirect_to new_session_path, notice: t('.link_sent')
    else
      redirect_to new_session_path, notice: t('.verified_login')
    end
  end

  def show
    user = User.find_by_token_for(:email_verification, params[:token])

    if user
      user.update_column(:verified_at, Time.current)
      redirect_to new_session_path, notice: t('.email_verified')
    else
      redirect_to new_email_verification_path, alert: t('.link_invalid')
    end
  end
end

