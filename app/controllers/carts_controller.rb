class CartsController < ApplicationController
  include CurrentCart
  before_action :set_cart, only: :show

  def show
    @items = Current.user&.cart.line_items.includes(:deal)
  end
end
