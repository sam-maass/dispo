class AllocationOptimizationService
  attr_reader :user

  def initialize(user)
    @user = user
  end

  def calculate_optimal_allocation
    portfolio_items = all_portfolio_items
    return {} if portfolio_items.empty?

    risk_free_rate = cash_return_rate
    risk_aversion = user.risk_aversion_coefficient || 3.0
    
    # Calculate optimal weights using Merton's formula
    optimal_weights = {}
    total_optimal_weight = 0

    portfolio_items.each do |item|
      next if item[:category] == "Cash" # Skip cash in optimization
      
      excess_return = item[:expected_return] - risk_free_rate
      variance = item[:volatility] ** 2
      
      # Merton's optimal weight: w* = (μ - r) / (γ * σ²)
      if variance > 0 && excess_return > 0
        optimal_weight = excess_return / (risk_aversion * variance)
        optimal_weights[item[:category]] = optimal_weight
        total_optimal_weight += optimal_weight
      else
        optimal_weights[item[:category]] = 0
      end
    end

    # Normalize weights to sum to less than 1 (remainder goes to cash)
    if total_optimal_weight > 1
      optimal_weights.each { |category, weight| optimal_weights[category] = weight / total_optimal_weight }
      total_optimal_weight = 1.0
    end

    # Add cash allocation (remainder)
    optimal_weights["Cash"] = 1.0 - total_optimal_weight
    optimal_weights["Cash"] = [optimal_weights["Cash"], 0].max # Ensure non-negative

    optimal_weights
  end

  def allocation_comparison
    current_allocation = current_allocation_with_human_capital
    optimal_weights = calculate_optimal_allocation
    total_portfolio_value = total_portfolio_value_with_human_capital

    comparison = []

    all_categories = (current_allocation.keys + optimal_weights.keys).uniq

    all_categories.each do |category|
      current_percent = current_allocation[category] || 0
      optimal_percent = (optimal_weights[category] || 0) * 100
      
      current_value = (current_percent / 100) * total_portfolio_value
      optimal_value = (optimal_percent / 100) * total_portfolio_value
      difference = optimal_value - current_value

      comparison << {
        category: category,
        current_percent: current_percent,
        optimal_percent: optimal_percent,
        current_value: current_value,
        optimal_value: optimal_value,
        difference: difference,
        recommendation: recommendation_text(difference)
      }
    end

    comparison.sort_by { |item| -item[:current_value] }
  end

  private

  def all_portfolio_items
    items = []
    
    # Add financial assets - get unique categories
    category_names = user.assets.joins(:asset_category).distinct.pluck('asset_categories.name')
    category_names.each do |category_name|
      category = AssetCategory.find_by(name: category_name)
      next unless category
      
      items << {
        category: category.name,
        expected_return: category.preset_expected_return,
        volatility: category.preset_volatility
      }
    end

    # Add human capital
    if user.human_capital > 0
      items << {
        category: "Human Capital",
        expected_return: 0.03, # 3% real return assumption
        volatility: 0.15       # 15% volatility assumption
      }
    end

    items
  end

  def current_allocation_with_human_capital
    total_value = total_portfolio_value_with_human_capital
    return {} if total_value.zero?

    allocation = {}

    # Financial assets allocation
    financial_allocation = user.asset_allocation
    financial_allocation.each do |category, data|
      allocation[category] = data[:percentage]
    end

    # Human capital allocation
    if user.human_capital > 0
      human_capital_percent = (user.human_capital / total_value) * 100
      allocation["Human Capital"] = human_capital_percent
    end

    allocation
  end

  def total_portfolio_value_with_human_capital
    user.total_assets + user.human_capital
  end

  def cash_return_rate
    cash_category = user.asset_categories.find_by(name: "Cash")
    cash_category&.preset_expected_return || 0.005 # Default 0.5%
  end

  def recommendation_text(difference)
    if difference > 100 # Threshold for meaningful differences
      "Buy"
    elsif difference < -100
      "Sell" 
    else
      "Hold"
    end
  end
end