class LineItemsController < ApplicationController
  include CurrentCart
  before_action :set_cart

  def create
    deal = Deal.live.find_by_id(line_item_params[:deal_id])
    if deal.nil?
      render plain: 'Deal does not exist or is not live now.', status: :not_found
      return
    end
    @line_item = @cart.line_items.build(deal: deal, price: deal.discounted_price )

    respond_to do |format|
      if @line_item.save
        format.html { redirect_to cart_path, notice: 'Deal was added to your cart.' }
        format.json { render json: line_item_json, status: :created }
      else
        format.html { redirect_to store_path, alert: @line_item.errors.full_messages.to_sentence, status: :see_other }
        format.json { render json: { errors: @line_item.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @line_item = @cart.line_items.find_by_id(params[:id])
    if @line_item.nil?
      render plain: 'No items found in cart to destroy.', status: :not_found
      return
    end
    @line_item.destroy
    respond_to do |format|
      format.html { redirect_to cart_path, notice: 'Deal was removed from your cart.', status: :see_other }
      format.json { head :no_content }
    end
  end

  def update
  end

  private def line_item_params
    params.expect(line_item: [:deal_id])
  end
end
