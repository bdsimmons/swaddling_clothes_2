class VisitItemsController < ApplicationController
  before_action :set_visit
  before_action :set_visit_item, only: [ :update, :destroy ]

  def create
    item = Item.find(params[:item_id])
    @visit_item = @visit.visit_items.find_or_initialize_by(item: item)

    if @visit_item.new_record?
      @visit_item.amount = item.default_amount || 1
    else
      @visit_item.amount += 1
    end

    @visit_item.save

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @visit }
    end
  end

  def update
    change = params[:change].to_i
    @visit_item.amount += change

    if @visit_item.amount <= 0
      @visit_item.destroy
    else
      @visit_item.save
    end

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @visit }
    end
  end

  def destroy
    @visit_item.destroy

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @visit }
    end
  end

  private

  def set_visit
    @visit = Visit.find(params[:visit_id])
  end

  def set_visit_item
    @visit_item = @visit.visit_items.find(params[:id])
  end
end
