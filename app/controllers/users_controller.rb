class UsersController < ApplicationController
  allow_unauthenticated_access only: %i[new create]

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    respond_to do |format|
      if @user.save
        @user.send_verification_mail
        format.html { redirect_to new_session_path, notice: 'Check your inbox to verify your mail.' }
        format.json { render json: { id: @user.id, email_address: @user.email_address, role: @user.role }, status: :created }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  private def user_params
    params.expect(user: [:name, :email_address, :password, :password_confirmation])
  end
end
