class Admin::BaseController < ApplicationController
  before_action :require_admin_role

  private def require_admin_role
    redirect_to store_path, alert: 'Only Admin can access this page.' unless Current.user&.role == 'admin'
  end
end
