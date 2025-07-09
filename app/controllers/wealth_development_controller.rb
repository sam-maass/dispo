class WealthDevelopmentController < ApplicationController
  include ActionView::Helpers::NumberHelper
  before_action :authenticate_user!
  
  def index
    @current_age = current_user.current_age
    @retirement_age = current_user.retirement_age
    @years_to_retirement = current_user.years_to_retirement
    
    # Initialize wealth calculator for consistent calculations
    @wealth_calculator = WealthCalculator.new(current_user)
    
    # Current financial state
    @current_assets = current_user.total_assets
    @current_human_capital = current_user.human_capital
    @current_total_wealth = @current_assets + @current_human_capital
    @monthly_disposable_income = current_user.disposable_income
    
    # Portfolio return information
    @portfolio_annual_return = current_user.total_portfolio_expected_annual_return
    @portfolio_monthly_return = current_user.total_portfolio_expected_monthly_return
    
    # Use centralized wealth calculator for consistent projections
    @wealth_projections = @wealth_calculator.wealth_projections_by_year
    
    # FIRE analysis - use centralized calculator
    @fire_age = @wealth_calculator.fire_age
    @fire_projections = current_user.fire_projections_by_year if @fire_age
    
    # Monthly contribution impact analysis
    @current_monthly_savings = @monthly_disposable_income
    @contribution_scenarios = [
      { increase: -500, label: "Reduce by $500" },
      { increase: -200, label: "Reduce by $200" },
      { increase: 0, label: "Current" },
      { increase: 200, label: "Increase by $200" },
      { increase: 500, label: "Increase by $500" },
      { increase: 1000, label: "Increase by $1000" }
    ]
  end
end