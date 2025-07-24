class AssetsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_asset, only: [:edit, :update, :destroy, :update_field]

  def index
    @assets = current_user.assets.includes(:asset_category).ordered_by_value
    @total_assets = current_user.total_assets
    @asset_categories = AssetCategory.available_for_user(current_user)
    
    # Group assets by main category - show all categories even if empty
    @grouped_assets = {}
    
    Asset.main_categories.each do |main_category|
      category_assets = @assets.select { |asset| asset.main_category == main_category }
      @grouped_assets[main_category] = category_assets
    end
    
    # Add "Other" category for any remaining assets
    other_assets = @assets.reject { |asset| Asset.main_categories.include?(asset.main_category) }
    @grouped_assets['Other'] = other_assets if other_assets.any?
  end

  def new
    @asset = current_user.assets.build
    @asset_categories = AssetCategory.available_for_user(current_user)
  end

  def create
    @asset = current_user.assets.build(asset_params)
    @asset_categories = AssetCategory.available_for_user(current_user)
    
    # Convert percentage inputs to decimal if provided
    if params[:asset][:expected_return].present?
      @asset.expected_return = params[:asset][:expected_return].to_f / 100.0
    end
    if params[:asset][:volatility].present?
      @asset.volatility = params[:asset][:volatility].to_f / 100.0
    end

    if @asset.save
      if request.xhr? || request.headers['Accept']&.include?('application/json')
        render json: { 
          status: 'success', 
          asset: {
            id: @asset.id,
            name: @asset.name,
            asset_category_id: @asset.asset_category_id,
            asset_category_name: @asset.asset_category.name,
            current_value: @asset.current_value,
            formatted_current_value: "#{current_user.currency_symbol}#{@asset.current_value.to_f.round(2)}",
            expected_return: @asset.expected_return,
            formatted_expected_return: @asset.formatted_expected_return,
            volatility: @asset.volatility,
            formatted_volatility: @asset.formatted_volatility,
            formatted_expected_monthly_return: @asset.formatted_expected_monthly_return,
            formatted_expected_monthly_return_amount: @asset.formatted_expected_monthly_return_amount,
            main_category: @asset.main_category
          }
        }
      else
        redirect_to assets_path, notice: 'Asset was successfully created.'
      end
    else
      if request.xhr? || request.headers['Accept']&.include?('application/json')
        render json: { 
          status: 'error', 
          errors: @asset.errors.full_messages 
        }, status: :unprocessable_entity
      else
        render :new, status: :unprocessable_entity
      end
    end
  end

  def edit
    @asset_categories = AssetCategory.available_for_user(current_user)
  end

  def update
    @asset_categories = AssetCategory.available_for_user(current_user)
    
    # Convert percentage inputs to decimal if provided
    update_params = asset_params.dup
    if params[:asset][:expected_return].present?
      update_params[:expected_return] = params[:asset][:expected_return].to_f / 100.0
    end
    if params[:asset][:volatility].present?
      update_params[:volatility] = params[:asset][:volatility].to_f / 100.0
    end
    
    if @asset.update(update_params)
      redirect_to assets_path, notice: 'Asset was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @asset.destroy
    redirect_to assets_path, notice: 'Asset was successfully deleted.'
  end

  def update_field
    field = params[:field]
    value = params[:value]
    
    # Convert percentage inputs to decimal for expected_return and volatility
    if field.in?(['expected_return', 'volatility']) && value.present?
      value = value.to_f / 100.0
    end
    
    if @asset.update(field => value)
      render json: { 
        status: 'success', 
        formatted_value: format_field_value(@asset, field),
        monthly_return: @asset.formatted_expected_monthly_return_amount
      }
    else
      render json: { 
        status: 'error', 
        errors: @asset.errors.full_messages 
      }, status: :unprocessable_entity
    end
  end

  def category_defaults
    category = AssetCategory.find(params[:category_id])
    render json: {
      expected_return: (category.preset_expected_return * 100).round(2),
      volatility: (category.preset_volatility * 100).round(2)
    }
  end

  private

  def set_asset
    @asset = current_user.assets.find(params[:id])
  end

  def asset_params
    params.require(:asset).permit(:name, :current_value, :asset_category_id, :expected_return, :volatility, :description)
  end

  def format_field_value(asset, field)
    case field
    when 'current_value'
      "#{current_user.currency_symbol}#{asset.current_value.to_f.round(2)}"
    when 'expected_return'
      asset.formatted_expected_return
    when 'volatility'
      asset.formatted_volatility
    else
      asset.send(field)
    end
  end
end