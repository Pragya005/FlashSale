module CurrentUserAddresses
  extend ActiveSupport::Concern
  include CurrentUser
  private def set_addresses
    @addresses = @current_user.addresses.order(created_at: :desc)
  end

  private def get_selected_address
    @selected_address = find_address(params[:address_id]) ||
                        find_address(session[:cart_selected_address_id]) ||
                        @addresses.first
    session[:cart_selected_address_id] = @selected_address&.id
  end

  private def find_address(id)
    @addresses.find_by(id: id) if id.present?
  end
end
