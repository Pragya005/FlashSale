class UsersController < ApplicationController
  include CurrentUser
  allow_unauthenticated_access only: %i[new create]
  before_action :set_current_user, only: [:addresses, :destroy]
  before_action :set_user, only: :destroy

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    respond_to do |format|
      if @user.save
        @user.send_verification_mail
        format.html { redirect_to new_session_path, notice: t('.verification_email_sent') }
        format.json { render json: { id: @user.id, email_address: @user.email_address, role: @user.role }, status: :created }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def addresses
    @addresses = @current_user.addresses.order(created_at: :desc)
  end

  def profile
    @user = Current.user
  end

  def destroy
    unless @user == @current_user
      redirect_to store_path, alert: t('.destruction_alert'), status: :see_other
      return
    end

    if @user.destroy
      cookies.delete(:session_id)
      redirect_to new_session_path, notice: t('.deleted'), status: :see_other
    else
      redirect_to store_path, alert: t('.deletion_failed'), status: :see_other
    end
  end

  private def set_user
    @user = User.find_by_id(params[:id])
  end

  private def user_params
    params.expect(user: [:name, :email_address, :password, :password_confirmation])
  end
end
