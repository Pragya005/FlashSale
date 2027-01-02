class CartsController < ApplicationController
  include CurrentCart
  include CurrentUserAddresses
  before_action :set_current_user
  before_action :set_addresses
  before_action :set_cart
  before_action :remove_expired_deals_from_cart

  def show
    @items = @current_cart.line_items.includes(:deal)
    get_selected_address
  end

  private def remove_expired_deals_from_cart
    @removed_items = @current_cart.remove_expired_deals!
  end
end
