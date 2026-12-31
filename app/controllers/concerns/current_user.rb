module CurrentUser
  private def set_current_user
    @current_user = Current.user
  end
end
