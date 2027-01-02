class StoreController < ApplicationController
  include CurrentCart
  before_action :set_current_user
  before_action :set_cart, only: :index

  def index
    @deals = Deal.live.with_attached_images.limit(Deal::MAX_DEALS_PER_DAY).to_a
    @cart_deal_ids = @current_cart ? @current_cart.line_items.where(deal_id: @deals).pluck(:deal_id) : []
    if @deals.empty?
      @past_deals = Deal.expired.with_attached_images.order(publishes_on: :desc, created_at: :desc).limit(Deal::MAX_DEALS_PER_DAY).to_a
    end
  end

  def upcoming_deals
    @deals = Deal.published.where(publishes_on: Date.tomorrow).limit(Deal::MAX_DEALS_PER_DAY)
  end

  def past_deals
    @deals = Deal.expired.with_attached_images.order(publishes_on: :desc).paginate(page: params[:page], per_page: 10)
  end
end
