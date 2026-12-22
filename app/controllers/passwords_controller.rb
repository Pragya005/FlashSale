class PasswordsController < ApplicationController
  allow_unauthenticated_access
  before_action :set_user_by_token, only: %i[ edit update ]
  before_action :set_user, only: :create
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_password_path, alert: t('try_again_later') }

  def new
  end

  def create
    PasswordsMailer.reset(@user).deliver_later
    redirect_to new_session_path, notice: t('.notice')
      
    # redirect_to new_user_path, notice: 'User doesn\'t exists. Sign Up to continue.'
  end

  def edit
  end

  def update
    if @user.update(params.permit(:password, :password_confirmation))
      @user.sessions.destroy_all
      redirect_to new_session_path, notice: t('.notice')
    else
      redirect_to edit_password_path(params[:token]), alert: t('.alert')
    end
  end

  private def set_user
    unless @user = User.find_by(email_address: params[:email_address])
      redirect_to new_session_path, notice: t('.user_not_found')
    end
  end

  private def set_user_by_token
    @user = User.find_by_password_reset_token!(params[:token])
  rescue ActiveSupport::MessageVerifier::InvalidSignature
    redirect_to new_password_path, alert: t('.invalid_token')
  end
end
