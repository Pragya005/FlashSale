class Admin::DealsController < Admin::BaseController
  before_action :set_deal, only: %i[show edit update destroy publish unpublish]

  def index
    @deals = Deal.order(created_at: :desc)
  end

  def show
  end

  def new
    @deal = Deal.new
  end

  def create
    @deal = Deal.new(deal_params)
    respond_to do |format|
      if @deal.save
        format.html { redirect_to admin_deal_path(@deal), notice: t('.created') }
        format.json { render json: @deal, status: :created }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @deal.errors, status: :unprocessable_entity }
      end
    end
  end

  def edit
  end

  def update
    respond_to do |format|
      if @deal.update(deal_params)
        format.html { redirect_to admin_deal_path(@deal), notice: t('.updated'), status: :see_other }
        format.json { render json: @deal, status: :ok }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @deal.errors, status: :unprocessable_entity }
      end
    end
  end

  def publish
    if @deal.published?
      redirect_to admin_deal_path(@deal), notice: t('.already_published'), status: :see_other
      return
    end
    if @deal.update(status: :published)
      redirect_to admin_deal_path(@deal), notice: t('.published'), status: :see_other
    else
      redirect_to admin_deal_path(@deal),
        alert: t('.publish_failed', errors: @deal.errors.full_messages.to_sentence), status: :see_other
    end
  end

  def unpublish
    if @deal.draft?
      redirect_to admin_deal_path(@deal), notice: t('.not_yet_published'), status: :see_other
      return
    end
    if @deal.update(status: :draft)
      redirect_to admin_deal_path(@deal), notice: t('.unpublished'), status: :see_other
    else
      redirect_to admin_deal_path(@deal),
        alert: t('.unpublish_failed', errors: @deal.errors.full_messages.to_sentence), status: :see_other
    end
  end

  def destroy
    respond_to do |format|
      if @deal.destroy
        format.html { redirect_to admin_deals_path, notice: t('.deleted'), status: :see_other }
        format.json { head :no_content }
      else
        format.html { redirect_to admin_deal_path(@deal), alert: t('.delete_failed'), status: :see_other }
        format.json { render json: @deal.errors, status: :unprocessable_entity }
      end
    end
  end

  private def set_deal
    @deal = Deal.find_by_permalink(params[:id])
  end

  private def deal_params
    params.expect(deal: [:title, :permalink, :description, :price, :discounted_price, :quantity, :tax_percentage, :publishes_on, images: []])
  end
end
