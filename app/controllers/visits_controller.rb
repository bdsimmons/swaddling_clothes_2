class VisitsController < ApplicationController
  before_action :set_visit, only: [ :show, :edit, :update, :destroy ]
  before_action :set_client, only: [ :new, :create ]

  def show
    @categories = Category.includes(:items).where(items: { available: true }).order(:name)
  end

  def new
    @visit = @client.visits.build(date: Date.current)
  end

  def create
    @visit = @client.visits.build(visit_params)
    @visit.user = current_user

    if @visit.save
      redirect_to @visit, notice: "Visit started. Add items below."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @visit.update(visit_params)
      redirect_to @visit, notice: "Visit updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    client = @visit.client
    @visit.destroy
    redirect_to client, notice: "Visit deleted."
  end

  private

  def set_visit
    @visit = Visit.find(params[:id])
  end

  def set_client
    @client = Client.find(params[:client_id])
  end

  def visit_params
    params.require(:visit).permit(:date)
  end
end
