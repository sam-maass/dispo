class AllocationController < ApplicationController
  before_action :authenticate_user!

  def index
    @optimization_service = AllocationOptimizationService.new(current_user)
    @allocation_comparison = @optimization_service.allocation_comparison
    @total_portfolio_value = @optimization_service.send(:total_portfolio_value_with_human_capital)
    @human_capital = current_user.human_capital
    @total_financial_assets = current_user.total_assets
    @risk_aversion = current_user.risk_aversion_coefficient || 3.0
  end
end
