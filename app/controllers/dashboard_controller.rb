class DashboardController < ApplicationController
  include ActionView::Helpers::NumberHelper
  before_action :authenticate_user!
  
  def index
    @portfolio_monthly_return = current_user.formatted_total_portfolio_expected_monthly_return
    @portfolio_monthly_return_amount = current_user.formatted_total_portfolio_expected_monthly_return_amount
    
    # Initialize wealth calculator for consistent calculations
    @wealth_calculator = WealthCalculator.new(current_user)
    
    # Hero tile KPIs
    @wealth = number_to_currency(current_user.total_assets + current_user.human_capital, unit: current_user.currency_symbol)
    @financial_capital = number_to_currency(current_user.total_assets, unit: current_user.currency_symbol)
    @human_capital = number_to_currency(current_user.human_capital, unit: current_user.currency_symbol)
    
    @monthly_gain = number_to_currency(current_user.total_monthly_gain, unit: current_user.currency_symbol)
    @portfolio_returns = number_to_currency(current_user.total_portfolio_expected_monthly_return_amount, unit: current_user.currency_symbol)
    @disposable_income = number_to_currency(current_user.disposable_income, unit: current_user.currency_symbol)
    
    # Use centralized wealth calculator for consistent calculations
    @retirement_wealth = number_to_currency(@wealth_calculator.projected_retirement_wealth, unit: current_user.currency_symbol)
    @fire_age = @wealth_calculator.fire_age ? "#{@wealth_calculator.fire_age} years" : (@wealth_calculator.fire_achieved? ? "FIRE achieved" : "N/A")
    @monthly_annuity = current_user.formatted_monthly_annuity_at_retirement
    @portfolio_annual_return = current_user.formatted_total_portfolio_expected_annual_return
  end
end
