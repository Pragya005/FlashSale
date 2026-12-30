class CartsController < ApplicationController
  include CurrentCart
  before_action :set_cart, only: :show

  def show
    @items = Current.user&.cart.line_items.includes(:deal)
    @addresses = Current.user.addresses.order(:created_at)
    @selected_address = if params[:address_id].present?
      @addresses.find_by_id(params[:address_id])
    elsif session[:cart_selected_address_id].present?
      @addresses.find_by(id: session[:cart_selected_address_id]) || @addresses.first
    else
      @addresses.first
    end
    session[:cart_selected_address_id] = @selected_address&.id
  end
end
