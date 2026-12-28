class AddressesController < ApplicationController
  before_action :set_address, only: %i[edit update destroy]

  def new
    @address = Current.user.addresses.new
  end

  def create
    @address = Current.user.addresses.new(address_params)

    respond_to do |format|
      if @address.save
        format.html { redirect_to user_addresses_path, notice: "Address was successfully created." }
        format.json { render json: address_json, status: :created }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: { errors: @address.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def edit
  end

  def update
    respond_to do |format|
      if @address.update(address_params)
        format.html { redirect_to user_addresses_path, notice: "Address was successfully updated." }
        format.json { render json: address_json, status: :ok }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: { errors: @address.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @address.destroy!

    respond_to do |format|
      format.html { redirect_to user_addresses_path, notice: "Address was successfully deleted.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private def set_address
    @address = Current.user.addresses.find(params[:id])
  end

  private def address_params
    params.expect(address: %i[house_no street city state country postal_code landmark save_as phone_no alternate_phone_no])
  end

  private def address_json
    @address.as_json(only: %i[id house_no street city state country postal_code landmark save_as phone_no alternate_phone_no])
  end
end
