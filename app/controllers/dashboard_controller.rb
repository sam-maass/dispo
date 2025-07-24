class DashboardController < ApplicationController
  include ActionView::Helpers::NumberHelper
  before_action :authenticate_user!
  
  def index
    # Preload assets to avoid N+1 queries
    current_user.assets.load
    
    @portfolio_monthly_return = current_user.formatted_total_portfolio_expected_monthly_return
    @portfolio_monthly_return_amount = current_user.formatted_total_portfolio_expected_monthly_return_amount
    
    # Hero tile KPIs - simple calculations only
    @wealth = number_to_currency(current_user.total_assets + current_user.human_capital, unit: current_user.currency_symbol)
    @financial_capital = number_to_currency(current_user.total_assets, unit: current_user.currency_symbol)
    @human_capital = number_to_currency(current_user.human_capital, unit: current_user.currency_symbol)
    
    @monthly_gain = number_to_currency(current_user.total_monthly_gain, unit: current_user.currency_symbol)
    @portfolio_returns = number_to_currency(current_user.total_portfolio_expected_monthly_return_amount, unit: current_user.currency_symbol)
    @disposable_income = number_to_currency(current_user.disposable_income, unit: current_user.currency_symbol)
    
    # Simple retirement calculations without complex projections
    @retirement_wealth = number_to_currency(current_user.simple_projected_retirement_wealth, unit: current_user.currency_symbol)
    @fire_age = current_user.simple_fire_age
    @monthly_annuity = current_user.formatted_monthly_annuity_at_retirement
    @portfolio_annual_return = current_user.formatted_total_portfolio_expected_annual_return
  end
end
