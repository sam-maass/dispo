class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  
  # Associations
  has_many :income_sources, dependent: :destroy
  has_many :expense_categories, dependent: :destroy
  has_many :category_expenses, dependent: :destroy
  has_many :asset_categories, dependent: :destroy
  has_many :assets, dependent: :destroy
  has_many :liability_categories, dependent: :destroy
  has_many :liabilities, dependent: :destroy
  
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
  
  # Asset and liability calculations
  def total_assets
    assets.sum(:current_value)
  end
  
  def total_liabilities
    liabilities.sum(:current_balance)
  end
  
  def net_worth
    total_assets - total_liabilities
  end
  
  def asset_allocation
    return {} if total_assets.zero?
    
    allocation = {}
    assets.joins(:asset_category).group('asset_categories.name').sum(:current_value).each do |category, value|
      allocation[category] = {
        value: value,
        percentage: (value / total_assets * 100).round(2)
      }
    end
    allocation
  end
  
  def formatted_total_assets
    "#{currency_symbol}#{total_assets.to_f.round(2)}"
  end
  
  def formatted_total_liabilities
    "#{currency_symbol}#{total_liabilities.to_f.round(2)}"
  end
  
  def formatted_net_worth
    "#{currency_symbol}#{net_worth.to_f.round(2)}"
  end
  
  # New KPI calculations
  def lifetime_net_worth
    net_worth + human_capital
  end
  
  def savings_rate
    return 0 if total_monthly_income.zero?
    (disposable_income / total_monthly_income * 100).round(1)
  end
  
  def financial_runway
    return 0 if total_monthly_expenses.zero?
    (total_assets / total_monthly_expenses).round(1)
  end
  
  def formatted_lifetime_net_worth
    "#{currency_symbol}#{lifetime_net_worth.to_f.round(2)}"
  end
  
  def formatted_savings_rate
    "#{savings_rate}%"
  end
  
  def formatted_financial_runway
    "#{financial_runway} months"
  end

  # Portfolio return calculations
  def total_portfolio_expected_annual_return
    return 0 if total_assets.zero?
    
    weighted_return = assets.sum { |asset| asset.current_value * asset.expected_return }
    weighted_return / total_assets
  end

  def total_portfolio_expected_monthly_return
    (1 + total_portfolio_expected_annual_return)**(1.0/12) - 1
  end

  def total_portfolio_expected_monthly_return_amount
    assets.sum(&:expected_monthly_return_amount)
  end

  def formatted_total_portfolio_expected_monthly_return
    "#{(total_portfolio_expected_monthly_return * 100).round(2)}%"
  end

  def formatted_total_portfolio_expected_annual_return
    "#{(total_portfolio_expected_annual_return * 100).round(2)}%"
  end

  def formatted_total_portfolio_expected_monthly_return_amount
    "#{currency_symbol}#{total_portfolio_expected_monthly_return_amount.to_f.round(2)}"
  end

  # Monthly gain calculation (portfolio returns + disposable income)
  def total_monthly_gain
    total_portfolio_expected_monthly_return_amount + disposable_income
  end

  def formatted_total_monthly_gain
    "#{currency_symbol}#{total_monthly_gain.to_f.round(2)}"
  end

  # Wealth at retirement calculation
  def projected_retirement_wealth
    WealthCalculator.new(self).projected_retirement_wealth
  end

  def formatted_projected_retirement_wealth
    "#{currency_symbol}#{projected_retirement_wealth.to_f.round(2)}"
  end

  # Retirement progress percentage (based on age)
  def retirement_progress_percentage
    return 0 unless profile_complete_for_human_capital?
    return 100 if years_to_retirement <= 0
    
    working_years = retirement_age - 22 # Assume work starts at 22
    years_worked = current_age - 22
    
    return 0 if years_worked <= 0
    return 100 if years_worked >= working_years
    
    (years_worked.to_f / working_years * 100).round(1)
  end

  # FIRE Age calculation (when you can live off 4% of portfolio)
  def fire_age
    WealthCalculator.new(self).fire_age
  end

  def fire_achieved?
    WealthCalculator.new(self).fire_achieved?
  end

  # Monthly annuity at retirement age (4% rule applied to projected retirement wealth)
  def monthly_annuity_at_retirement
    return 0 unless profile_complete_for_human_capital?
    return 0 if years_to_retirement <= 0
    
    # Apply 4% rule to projected retirement wealth
    annual_annuity = projected_retirement_wealth * 0.04
    annual_annuity / 12
  end

  def formatted_fire_age
    age = fire_age
    return "FIRE achieved" if fire_achieved?
    return "N/A" unless age
    "#{age} years"
  end

  def formatted_monthly_annuity_at_retirement
    "#{currency_symbol}#{monthly_annuity_at_retirement.to_f.round(2)}"
  end

  # Wealth projections by year using actual portfolio returns
  def wealth_projections_by_year
    WealthCalculator.new(self).wealth_projections_by_year
  end

  # FIRE projections by year (until FIRE age)
  def fire_projections_by_year
    return [] unless fire_age
    
    annual_expenses = total_monthly_expenses * 12
    fire_target = annual_expenses * 25
    annual_return_rate = total_portfolio_expected_annual_return > 0 ? total_portfolio_expected_annual_return : 0.05
    monthly_return_rate = (1 + annual_return_rate)**(1.0/12) - 1
    monthly_savings = disposable_income > 0 ? disposable_income : 0
    current_assets = total_assets
    
    projections = []
    years_to_fire = fire_age - current_age
    
    (0..years_to_fire).each do |year|
      months = year * 12
      
      # Future value of current assets
      future_assets = current_assets * ((1 + annual_return_rate) ** year)
      
      # Future value of monthly savings
      if monthly_savings > 0 && monthly_return_rate > 0 && months > 0
        future_savings = monthly_savings * (((1 + monthly_return_rate) ** months - 1) / monthly_return_rate)
      else
        future_savings = monthly_savings * months
      end
      
      total_wealth = future_assets + future_savings
      fire_progress = (total_wealth / fire_target * 100).round(1)
      
      projections << {
        year: current_age + year,
        age: current_age + year,
        total_wealth: total_wealth,
        fire_target: fire_target,
        fire_progress: fire_progress,
        monthly_passive_income: total_wealth * 0.04 / 12,
        monthly_expenses: total_monthly_expenses
      }
    end
    
    projections
  end

  # Calculate wealth impact of different monthly contribution amounts
  def wealth_impact_by_contribution(contribution_change)
    return 0 unless profile_complete_for_human_capital?
    return 0 if years_to_retirement <= 0
    
    adjusted_monthly_savings = disposable_income + contribution_change
    return 0 if adjusted_monthly_savings < 0
    
    # Use actual portfolio return rate (weighted average of user's assets)
    annual_return_rate = total_portfolio_expected_annual_return > 0 ? total_portfolio_expected_annual_return : 0.05
    monthly_return_rate = (1 + annual_return_rate)**(1.0/12) - 1
    months_to_retirement = years_to_retirement * 12
    
    # Future value of current assets (unchanged)
    future_value_current_assets = total_assets * ((1 + annual_return_rate) ** years_to_retirement)
    
    # Future value of adjusted monthly savings
    if adjusted_monthly_savings > 0 && monthly_return_rate > 0
      future_value_adjusted_savings = adjusted_monthly_savings * 
        (((1 + monthly_return_rate) ** months_to_retirement - 1) / monthly_return_rate)
    else
      future_value_adjusted_savings = adjusted_monthly_savings * months_to_retirement
    end
    
    future_value_current_assets + future_value_adjusted_savings
  end

  # Capital gains tax calculation with German brackets
  def calculate_capital_gains_tax(capital_gains)
    WealthCalculator.new(self).send(:calculate_capital_gains_tax, capital_gains)
  end

  private

  def months_remaining_in_current_year
    WealthCalculator.new(self).send(:months_remaining_in_current_year)
  end

  def months_until_retirement_in_final_year
    WealthCalculator.new(self).send(:months_until_retirement_in_final_year)
  end

  private

  def human_capital_at_age(age)
    return 0 if age >= retirement_age
    
    years_remaining = retirement_age - age
    return 0 if years_remaining <= 0
    
    # Simple human capital calculation - can be enhanced
    annual_income = total_monthly_income * 12
    discount_rate = 0.03 # Conservative discount rate for human capital
    
    # Present value of future income stream
    if discount_rate > 0
      annual_income * (1 - (1 + discount_rate) ** -years_remaining) / discount_rate
    else
      annual_income * years_remaining
    end
  end
  
  def should_validate_profile?
    false # Only validate when explicitly updating profile
  end
  
  def retirement_age_must_be_greater_than_current_age
    return unless current_age && retirement_age
    
    if retirement_age <= current_age
      errors.add(:retirement_age, "must be greater than your current age (#{current_age})")
    end
  end

  def calculate_years_to_target(current_value, monthly_savings, monthly_rate, target)
    # Iterative solution for compound interest with regular payments
    # FV = PV(1+r)^t + PMT[((1+r)^t - 1)/r]
    years = 1
    max_years = 100 # Safety limit
    
    while years <= max_years
      months = years * 12
      future_value_current = current_value * ((1 + monthly_rate) ** months)
      
      if monthly_rate > 0
        future_value_payments = monthly_savings * (((1 + monthly_rate) ** months - 1) / monthly_rate)
      else
        future_value_payments = monthly_savings * months
      end
      
      total_future_value = future_value_current + future_value_payments
      
      return years if total_future_value >= target
      years += 1
    end
    
    max_years # Return max if target not reached
  end
end
