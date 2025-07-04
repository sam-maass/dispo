class LiabilitiesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_liability, only: [:edit, :update, :destroy]

  def index
    @liabilities = current_user.liabilities.includes(:liability_category).ordered_by_balance
    @total_liabilities = current_user.total_liabilities
    @liability_categories = LiabilityCategory.available_for_user(current_user)
  end

  def new
    @liability = current_user.liabilities.build
    @liability_categories = LiabilityCategory.available_for_user(current_user)
  end

  def create
    @liability = current_user.liabilities.build(liability_params)
    @liability_categories = LiabilityCategory.available_for_user(current_user)

    if @liability.save
      redirect_to liabilities_path, notice: 'Liability was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @liability_categories = LiabilityCategory.available_for_user(current_user)
  end

  def update
    @liability_categories = LiabilityCategory.available_for_user(current_user)
    
    if @liability.update(liability_params)
      redirect_to liabilities_path, notice: 'Liability was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @liability.destroy
    redirect_to liabilities_path, notice: 'Liability was successfully deleted.'
  end

  private

  def set_liability
    @liability = current_user.liabilities.find(params[:id])
  end

  def liability_params
    params.require(:liability).permit(:name, :current_balance, :interest_rate, :description, :liability_category_id)
  end
end