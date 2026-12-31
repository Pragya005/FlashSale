class Admin::BaseController < ApplicationController
  before_action :require_admin_role

  private def require_admin_role
    redirect_to store_path, alert: t('admin.access_denied') unless Current.user&.role == 'admin'
  end
end
