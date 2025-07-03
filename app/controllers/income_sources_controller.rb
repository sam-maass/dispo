class IncomeSourcesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_income_source, only: [:show, :edit, :update, :destroy]

  def index
    @income_sources = current_user.income_sources.order(:name)
  end

  def show
  end

  def new
    @income_source = current_user.income_sources.build
  end

  def create
    @income_source = current_user.income_sources.build(income_source_params)
    
    if @income_source.save
      redirect_to income_sources_path, notice: 'Income source was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @income_source.update(income_source_params)
      redirect_to income_sources_path, notice: 'Income source was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @income_source.destroy
    redirect_to income_sources_path, notice: 'Income source was successfully deleted.'
  end

  private

  def set_income_source
    @income_source = current_user.income_sources.find(params[:id])
  end

  def income_source_params
    params.require(:income_source).permit(:name, :monthly_amount, :description)
  end
end
