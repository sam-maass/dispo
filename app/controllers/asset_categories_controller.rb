class AssetCategoriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_asset_category, only: [ :edit, :update, :destroy ]

  def index
    @predefined_categories = AssetCategory.predefined
    @custom_categories = current_user.asset_categories.custom
  end

  def new
    @asset_category = current_user.asset_categories.build
  end

  def create
    @asset_category = current_user.asset_categories.build(asset_category_params)
    @asset_category.predefined = false

    if @asset_category.save
      redirect_to asset_categories_path, notice: "Asset category was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    # Only allow editing of custom categories
    redirect_to asset_categories_path, alert: "Cannot edit predefined categories." if @asset_category.predefined?
  end

  def update
    # Only allow updating of custom categories
    if @asset_category.predefined?
      redirect_to asset_categories_path, alert: "Cannot edit predefined categories."
      return
    end

    if @asset_category.update(asset_category_params)
      redirect_to asset_categories_path, notice: "Asset category was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    # Only allow deletion of custom categories
    if @asset_category.predefined?
      redirect_to asset_categories_path, alert: "Cannot delete predefined categories."
      return
    end

    if @asset_category.assets.any?
      redirect_to asset_categories_path, alert: "Cannot delete category with existing assets."
      return
    end

    @asset_category.destroy
    redirect_to asset_categories_path, notice: "Asset category was successfully deleted."
  end

  private

  def set_asset_category
    @asset_category = current_user.asset_categories.find(params[:id])
  end

  def asset_category_params
    params.require(:asset_category).permit(:name, :expected_return, :volatility)
  end
end
