class LiabilityCategoriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_liability_category, only: [ :edit, :update, :destroy ]

  def index
    @predefined_categories = LiabilityCategory.predefined
    @custom_categories = current_user.liability_categories.custom
  end

  def new
    @liability_category = current_user.liability_categories.build
  end

  def create
    @liability_category = current_user.liability_categories.build(liability_category_params)
    @liability_category.predefined = false

    if @liability_category.save
      redirect_to liability_categories_path, notice: "Liability category was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    # Only allow editing of custom categories
    redirect_to liability_categories_path, alert: "Cannot edit predefined categories." if @liability_category.predefined?
  end

  def update
    # Only allow updating of custom categories
    if @liability_category.predefined?
      redirect_to liability_categories_path, alert: "Cannot edit predefined categories."
      return
    end

    if @liability_category.update(liability_category_params)
      redirect_to liability_categories_path, notice: "Liability category was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    # Only allow deletion of custom categories
    if @liability_category.predefined?
      redirect_to liability_categories_path, alert: "Cannot delete predefined categories."
      return
    end

    if @liability_category.liabilities.any?
      redirect_to liability_categories_path, alert: "Cannot delete category with existing liabilities."
      return
    end

    @liability_category.destroy
    redirect_to liability_categories_path, notice: "Liability category was successfully deleted."
  end

  private

  def set_liability_category
    @liability_category = current_user.liability_categories.find(params[:id])
  end

  def liability_category_params
    params.require(:liability_category).permit(:name, :description)
  end
end
