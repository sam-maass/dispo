class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  
  # Associations
  has_many :income_sources, dependent: :destroy
  has_many :expense_categories, dependent: :destroy
  has_many :category_expenses, dependent: :destroy
  
  # Disposable income calculation
  def total_monthly_income
    income_sources.sum(:monthly_amount)
  end
  
  def total_monthly_expenses(month = Date.current.month, year = Date.current.year)
    category_expenses.for_month(month, year).sum("committed_amount + budgeted_amount")
  end
  
  def disposable_income(month = Date.current.month, year = Date.current.year)
    total_monthly_income - total_monthly_expenses(month, year)
  end
end
