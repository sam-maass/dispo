class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  
  # Associations
  has_many :income_sources, dependent: :destroy
  has_many :expense_categories, dependent: :destroy
  has_many :category_expenses, dependent: :destroy
  
  # Currency configuration
  SUPPORTED_CURRENCIES = {
    'USD' => { symbol: '$', name: 'US Dollar' },
    'EUR' => { symbol: '€', name: 'Euro' },
    'GBP' => { symbol: '£', name: 'British Pound' },
    'CAD' => { symbol: 'C$', name: 'Canadian Dollar' },
    'AUD' => { symbol: 'A$', name: 'Australian Dollar' },
    'JPY' => { symbol: '¥', name: 'Japanese Yen' }
  }.freeze
  
  validates :preferred_currency, inclusion: { in: SUPPORTED_CURRENCIES.keys }
  
  # Currency methods
  def currency_symbol
    SUPPORTED_CURRENCIES[preferred_currency][:symbol]
  end
  
  def currency_name
    SUPPORTED_CURRENCIES[preferred_currency][:name]
  end
  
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
