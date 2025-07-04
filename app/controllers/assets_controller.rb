class AssetsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_asset, only: [:edit, :update, :destroy]

  def index
    @assets = current_user.assets.includes(:asset_category).ordered_by_value
    @total_assets = current_user.total_assets
    @asset_categories = AssetCategory.available_for_user(current_user)
  end

  def new
    @asset = current_user.assets.build
    @asset_categories = AssetCategory.available_for_user(current_user)
  end

  def create
    @asset = current_user.assets.build(asset_params)
    @asset_categories = AssetCategory.available_for_user(current_user)

    if @asset.save
      redirect_to assets_path, notice: 'Asset was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @asset_categories = AssetCategory.available_for_user(current_user)
  end

  def update
    @asset_categories = AssetCategory.available_for_user(current_user)
    
    if @asset.update(asset_params)
      redirect_to assets_path, notice: 'Asset was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @asset.destroy
    redirect_to assets_path, notice: 'Asset was successfully deleted.'
  end

  private

  def set_asset
    @asset = current_user.assets.find(params[:id])
  end

  def asset_params
    params.require(:asset).permit(:name, :current_value, :asset_category_id)
  end
end