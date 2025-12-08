class ClientsController < ApplicationController
  before_action :set_client, only: [ :show, :edit, :update, :destroy ]

  def index
    @clients = if params[:query].present?
      query = params[:query].strip
      # Search by full name (first + last), individual names, or phone
      Client.where(
        "CONCAT(first_name, ' ', last_name) ILIKE :q OR first_name ILIKE :q OR last_name ILIKE :q OR phone ILIKE :q",
        q: "%#{query}%"
      )
    else
      Client.all
    end.order(:last_name, :first_name)
  end

  def show
  end

  def new
    @client = Client.new
  end

  def create
    @client = Client.new(client_params)
    if @client.save
      redirect_to @client, notice: "Client created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @client.update(client_params)
      redirect_to @client, notice: "Client updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @client.destroy
    redirect_to clients_path, notice: "Client deleted."
  end

  private

  def set_client
    @client = Client.find(params[:id])
  end

  def client_params
    params.require(:client).permit(
      :first_name, :last_name, :address, :city, :state, :zip,
      :phone, :email, :contact_preference, :is_pregnant,
      :referral_source, :has_home_church, :interested_in_our_congregation,
      :current_needs
    )
  end
end
