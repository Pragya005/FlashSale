module CurrentCart
  extend ActiveSupport::Concern

  private def set_cart
    @cart = Current.user.cart || Current.user.create_cart
  end
end