class ExpenseCategoriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_expense_category, only: [:edit, :update, :destroy]

  def index
    @predefined_categories = ExpenseCategory.predefined.order(:name)
    @custom_categories = current_user.expense_categories.order(:name)
  end

  def new
    @expense_category = current_user.expense_categories.build
  end

  def create
    @expense_category = current_user.expense_categories.build(expense_category_params)
    @expense_category.is_predefined = false
    
    if @expense_category.save
      redirect_to expense_categories_path, notice: 'Custom category was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @expense_category.update(expense_category_params)
      redirect_to expense_categories_path, notice: 'Category was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @expense_category.destroy
    redirect_to expense_categories_path, notice: 'Category was successfully deleted.'
  end

  private

  def set_expense_category
    @expense_category = current_user.expense_categories.find(params[:id])
  end

  def expense_category_params
    params.require(:expense_category).permit(:name)
  end
end
