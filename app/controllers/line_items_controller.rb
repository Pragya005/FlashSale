class LineItemsController < ApplicationController
  include CurrentCart
  before_action :set_current_user
  before_action :set_cart

  def create
    deal = Deal.live.find_by_id(line_item_params[:deal_id])
    if deal.nil?
      render plain: t('.not_found'), status: :not_found
      return
    end
    @line_item = @current_cart.line_items.build(deal: deal, price: deal.discounted_price)

    respond_to do |format|
      if @line_item.save
        format.html { redirect_to cart_path, notice: t('.notice') }
        format.json { render json: line_item_json, status: :created }
      else
        format.html { redirect_to store_path, alert: t('.alert', errors: @line_item.errors.full_messages.to_sentence), status: :see_other }
        format.json { render json: { errors: @line_item.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @line_item = @current_cart.line_items.find_by_id(params[:id])
    if @line_item.nil?
      render plain: t('.not_found'), status: :not_found
      return
    end
    @line_item.destroy
    respond_to do |format|
      format.html { redirect_to cart_path, notice: t('.notice'), status: :see_other }
      format.json { head :no_content }
    end
  end

  private def line_item_params
    params.expect(line_item: [:deal_id])
  end
end
