class WealthCalculator
  def initialize(user)
    @user = user
  end

  # Calculate projected retirement wealth with capital gains tax
  def projected_retirement_wealth
    return 0 unless @user.profile_complete_for_human_capital?
    return 0 if @user.years_to_retirement <= 0
    
    # Use the year-by-year projections to ensure consistency
    # This method should return the final year's ending assets
    projections = wealth_projections_by_year
    return 0 if projections.empty?
    
    projections.last[:ending_assets]
  end

  # Calculate FIRE age based on wealth projections
  def fire_age
    projections = wealth_projections_by_year
    fire_projection = projections.find { |p| p[:fire_achieved] }
    fire_projection ? fire_projection[:age] : nil
  end

  # Check if FIRE is currently achieved
  def fire_achieved?
    return false unless @user.profile_complete_for_human_capital?
    annual_expenses = @user.total_monthly_expenses * 12
    return false if annual_expenses <= 0
    
    fire_target = annual_expenses * 25
    @user.total_assets >= fire_target
  end

  # Calculate wealth projections by year with capital gains tax
  def wealth_projections_by_year
    return [] unless @user.profile_complete_for_human_capital?
    return [] if @user.years_to_retirement <= 0
    
    # Use actual portfolio return rate (weighted average of user's assets)
    annual_return_rate = @user.total_portfolio_expected_annual_return > 0 ? @user.total_portfolio_expected_annual_return : 0.05
    monthly_return_rate = (1 + annual_return_rate)**(1.0/12) - 1
    monthly_savings = @user.disposable_income > 0 ? @user.disposable_income : 0
    current_year = Date.current.year
    
    projections = []
    
    (0..@user.years_to_retirement).each do |year|
      # Calculate exact months for this period
      months_in_period = if year == 0
        # Current year: from current date to end of year
        months_remaining_in_current_year
      elsif year == @user.years_to_retirement
        # Retirement year: from start of year to retirement date
        months_until_retirement_in_final_year
      else
        # Full year
        12
      end
      
      # Starting assets for this year
      starting_assets = if year == 0
        @user.total_assets
      else
        # Assets from previous year's ending
        prev_projection = projections.last
        prev_projection[:ending_assets]
      end
      
      # Calculate returns and savings based on actual months
      if months_in_period > 0
        # Monthly compounding for exact number of months
        if monthly_return_rate > 0
          # Compound monthly return for exact months
          period_return_rate = (1 + monthly_return_rate) ** months_in_period - 1
        else
          period_return_rate = 0
        end
        
        # Portfolio return earned this period
        portfolio_return_amount = starting_assets * period_return_rate
        
        # Calculate capital gains tax on the portfolio return
        capital_gains_tax = calculate_capital_gains_tax(portfolio_return_amount)
        net_portfolio_return = portfolio_return_amount - capital_gains_tax
        
        # Savings contributions this period
        period_savings = monthly_savings * months_in_period
        
        # Calculate ending assets using natural flow
        ending_assets = starting_assets + net_portfolio_return + period_savings
      else
        portfolio_return_amount = 0
        capital_gains_tax = 0
        net_portfolio_return = 0
        period_savings = 0
        ending_assets = starting_assets
      end
      
      # For total wealth, use the ending_assets which already accounts for capital gains tax
      total_wealth = ending_assets
      
      # Check if FIRE is achieved at end of this period
      annual_expenses = @user.total_monthly_expenses * 12
      fire_target = annual_expenses > 0 ? annual_expenses * 25 : 0
      fire_achieved_this_period = fire_target > 0 && ending_assets >= fire_target
      
      # Only mark as FIRE achieved if it's the first time reaching the target
      fire_first_achieved = false
      if fire_achieved_this_period && projections.any?
        prev_projection = projections.last
        prev_ending_assets = prev_projection[:ending_assets]
        fire_first_achieved = prev_ending_assets < fire_target # First time crossing the threshold
      elsif fire_achieved_this_period && projections.empty?
        fire_first_achieved = true # First year and already achieved
      end
      
      projections << {
        calendar_year: current_year + year,
        age: @user.current_age + year,
        starting_assets: starting_assets,
        portfolio_return_amount: portfolio_return_amount,
        capital_gains_tax: capital_gains_tax,
        net_portfolio_return: net_portfolio_return,
        savings_contributions: period_savings,
        ending_assets: ending_assets,
        total_wealth: total_wealth,
        portfolio_return_rate: annual_return_rate,
        months_in_period: months_in_period,
        fire_achieved: fire_first_achieved,
        fire_target: fire_target
      }
    end
    
    projections
  end

  private

  # Capital gains tax calculation with German brackets
  def calculate_capital_gains_tax(capital_gains)
    return 0 if capital_gains <= 0
    
    # German capital gains tax brackets (hardcoded for now)
    tax_free_allowance = 1200 # €1,200 tax-free allowance
    tax_rate = 0.25 # 25% flat tax above allowance
    
    if capital_gains <= tax_free_allowance
      0
    else
      taxable_gains = capital_gains - tax_free_allowance
      taxable_gains * tax_rate
    end
  end

  def months_remaining_in_current_year
    current_date = Date.current
    end_of_year = Date.new(current_date.year, 12, 31)
    months_remaining = (end_of_year.year - current_date.year) * 12 + (end_of_year.month - current_date.month)
    
    # Add partial month if we're not at the beginning of the month
    if current_date.day > 1
      months_remaining += (end_of_year.day - current_date.day + 1) / end_of_year.day.to_f
    end
    
    [months_remaining, 0].max
  end

  def months_until_retirement_in_final_year
    return 0 unless @user.date_of_birth && @user.retirement_age
    
    # Calculate retirement date (birthday at retirement age)
    retirement_date = Date.new(Date.current.year + @user.years_to_retirement, @user.date_of_birth.month, @user.date_of_birth.day)
    start_of_retirement_year = Date.new(retirement_date.year, 1, 1)
    
    months_until_retirement = (retirement_date.year - start_of_retirement_year.year) * 12 + (retirement_date.month - start_of_retirement_year.month)
    
    # Add partial month
    if retirement_date.day > 1
      days_in_month = Date.new(retirement_date.year, retirement_date.month, -1).day
      months_until_retirement += retirement_date.day / days_in_month.to_f
    end
    
    [months_until_retirement, 0].max
  end
end