module SetUser
  private def set_user
    unless @user = User.find_by(email_address: params[:email_address])
      redirect_to new_user_path, notice: t('user_not_found')
    end
  end
end
