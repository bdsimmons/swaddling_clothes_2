class ChildrenController < ApplicationController
  before_action :set_client, only: [ :new, :create ]
  before_action :set_child, only: [ :edit, :update, :destroy ]

  def new
    @child = @client.children.build
  end

  def create
    @child = @client.children.build(child_params)
    if @child.save
      redirect_to @client, notice: "Child added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @child.update(child_params)
      redirect_to @child.client, notice: "Child updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    client = @child.client
    @child.destroy
    redirect_to client, notice: "Child removed."
  end

  private

  def set_client
    @client = Client.find(params[:client_id])
  end

  def set_child
    @child = Child.find(params[:id])
  end

  def child_params
    params.require(:child).permit(:first_name, :last_name, :date_of_birth)
  end
end
