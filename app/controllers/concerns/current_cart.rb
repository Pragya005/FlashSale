module CurrentCart
  include CurrentUser
  extend ActiveSupport::Concern

  private def set_cart
    @current_cart = @current_user.cart || @current_user.create_cart
  end
end
