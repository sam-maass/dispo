class CategoryExpensesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_current_month

  def index
    @categories = ExpenseCategory.available_for_user(current_user).order(:name)
    @category_expenses = current_user.category_expenses.for_month(@month, @year).includes(:expense_category).index_by(&:expense_category_id)
  end

  def update
    success_count = 0
    error_messages = []

    category_expenses_params.each do |category_id, amounts|
      category = ExpenseCategory.available_for_user(current_user).find_by(id: category_id)
      next unless category

      category_expense = current_user.category_expenses.find_or_initialize_by(
        expense_category: category,
        month: @month,
        year: @year
      )

      # Extract the amounts from the hash
      committed_amount = amounts[:committed_amount] || amounts['committed_amount'] || 0
      budgeted_amount = amounts[:budgeted_amount] || amounts['budgeted_amount'] || 0
      
      category_expense.committed_amount = committed_amount
      category_expense.budgeted_amount = budgeted_amount
      
      if category_expense.save
        success_count += 1
      else
        error_messages << "#{category.name}: #{category_expense.errors.full_messages.join(', ')}"
      end
    end

    if error_messages.empty?
      redirect_to expenses_path, notice: "Successfully updated #{success_count} expense categories."
    else
      redirect_to expenses_path, alert: "Some updates failed: #{error_messages.join('; ')}"
    end
  end

  private

  def set_current_month
    @month = params[:month]&.to_i || Date.current.month
    @year = params[:year]&.to_i || Date.current.year
  end

  def category_expenses_params
    params.require(:category_expenses).permit!
  end
end
