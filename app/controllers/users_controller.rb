class UsersController < ApplicationController
  allow_unauthenticated_access only: %i[new create]

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    respond_to do |format|
      if @user.save
        start_new_session_for @user
        format.html { redirect_to store_path, notice: "Welcome! Your account has been created successfuly." }
        format.json { render json: { id: @user.id, email_address: @user.email_address, role: @user.role }, status: :created }
      else
        flash.now[:alert] = "Something went wrong"
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  private def user_params
    params.expect(user: [:name, :email_address, :password, :password_confirmation])
  end
end
