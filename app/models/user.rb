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
  validates :retirement_age, presence: true, numericality: { greater_than: 18, less_than: 100 }
  validates :date_of_birth, presence: { message: "is required for human capital calculation" }, if: :should_validate_profile?
  validate :retirement_age_must_be_greater_than_current_age, if: :date_of_birth?
  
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
  
  # Human capital calculation
  def human_capital
    return 0 unless profile_complete_for_human_capital?
    return 0 if disposable_income <= 0
    
    disposable_income * months_to_retirement
  end
  
  def current_age
    return nil unless date_of_birth
    ((Date.current - date_of_birth) / 365.25).floor
  end
  
  def years_to_retirement
    return nil unless date_of_birth && retirement_age
    [retirement_age - current_age, 0].max
  end
  
  def months_to_retirement
    return 0 unless years_to_retirement
    years_to_retirement * 12
  end
  
  def profile_complete_for_human_capital?
    date_of_birth.present? && retirement_age.present?
  end
  
  private
  
  def should_validate_profile?
    false # Only validate when explicitly updating profile
  end
  
  def retirement_age_must_be_greater_than_current_age
    return unless current_age && retirement_age
    
    if retirement_age <= current_age
      errors.add(:retirement_age, "must be greater than your current age (#{current_age})")
    end
  end
end
