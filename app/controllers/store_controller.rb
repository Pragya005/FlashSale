class StoreController < ApplicationController
  def index
    @deals = Deal.live.with_attached_images.limit(Deal::MAX_DEALS_PER_DAY).to_a
    if @deals.empty?
      @past_deals = Deal.expired.with_attached_images.order(publishes_on: :desc, created_at: :desc).limit(Deal::MAX_DEALS_PER_DAY).to_a
    end
  end
end
