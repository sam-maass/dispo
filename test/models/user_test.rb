require "test_helper"

class UserTest < ActiveSupport::TestCase
  def create_test_user(counter = nil)
    counter ||= Time.now.to_i
    User.create!(
      email: "test#{counter}@example.com",
      password: "password",
      date_of_birth: 30.years.ago,
      retirement_age: 65,
      preferred_currency: "USD"
    )
  end

  # Test retirement wealth calculation with known values
  test "projected_retirement_wealth with current assets and monthly savings" do
    # Setup: 35-year-old with $50,000 assets, $1,000 monthly disposable income, 7% return
    counter = Time.now.to_i
    @user = create_test_user(counter)
    
    # Create assets totaling $50,000 with 7% expected return
    asset_category = AssetCategory.create!(
      name: "Test Stocks #{counter}",
      predefined: true,
      expected_return: 0.07,
      volatility: 0.15
    )
    
    @user.assets.create!(
      name: "Test Asset",
      current_value: 50000,
      asset_category: asset_category
    )
    
    # Mock disposable income of $1,000
    @user.stub(:disposable_income, 1000) do
      @user.stub(:total_monthly_income, 5000) do
        @user.stub(:total_monthly_expenses, 4000) do
          
          # Expected calculation:
          # Current assets: $50,000 × (1.07)^30 = $380,613
          # Monthly savings: $1,000 × annuity_formula ≈ $1,006,266
          # Total: ~$1,386,879
          
          wealth = @user.projected_retirement_wealth
          
          # Allow for small rounding differences
          expected_wealth = 1_386_879
          assert_in_delta expected_wealth, wealth, 1000, 
            "Expected wealth around $1,386,879, got $#{wealth.round}"
        end
      end
    end
  end

  test "projected_retirement_wealth with zero assets" do
    @user = create_test_user(Time.now.to_i + 1)
    
    # Mock $500 monthly disposable income, no assets
    @user.stub(:disposable_income, 500) do
      @user.stub(:total_monthly_income, 3000) do
        @user.stub(:total_monthly_expenses, 2500) do
          
          # Expected: Only annuity calculation
          # $500 × annuity_formula at 5% for 30 years ≈ $398,969
          
          wealth = @user.projected_retirement_wealth
          expected_wealth = 398_969 # 5% fallback rate
          
          assert_in_delta expected_wealth, wealth, 1000,
            "Expected wealth around $398,969, got $#{wealth.round}"
        end
      end
    end
  end

  test "projected_retirement_wealth with negative disposable income" do
    @user = create_test_user
    
    # Create $100,000 in assets
    asset_category = AssetCategory.create!(
      name: "Test Stocks #{@user_counter}",
      predefined: true,
      expected_return: 0.06,
      volatility: 0.15
    )
    
    @user.assets.create!(
      name: "Test Asset", 
      current_value: 100000,
      asset_category: asset_category
    )
    
    # Mock negative disposable income
    @user.stub(:disposable_income, -200) do
      @user.stub(:total_monthly_income, 4000) do
        @user.stub(:total_monthly_expenses, 4200) do
          
          # Expected: Only current assets growth, no monthly savings
          # $100,000 × (1.06)^30 = $574,349
          
          wealth = @user.projected_retirement_wealth
          expected_wealth = 574_349
          
          assert_in_delta expected_wealth, wealth, 1000,
            "Expected wealth around $574,349, got $#{wealth.round}"
        end
      end
    end
  end

  test "projected_retirement_wealth returns zero for incomplete profile" do
    # User without date_of_birth or retirement_age
    @user_counter += 1
    incomplete_user = User.create!(email: "test#{@user_counter}@example.com", password: "password")
    
    assert_equal 0, incomplete_user.projected_retirement_wealth
  end

  test "projected_retirement_wealth returns zero for zero years to retirement" do
    # 65-year-old with retirement age 65
    @user_counter += 1
    @user = User.create!(
      email: "test#{@user_counter}@example.com",
      password: "password",
      date_of_birth: 65.years.ago,
      retirement_age: 65,
      preferred_currency: "USD"
    )
    
    assert_equal 0, @user.projected_retirement_wealth
  end

  test "compound interest monthly rate conversion" do
    @user = create_test_user
    
    # Create asset with 7% annual return
    asset_category = AssetCategory.create!(
      name: "Test Stocks #{@user_counter}",
      predefined: true,
      expected_return: 0.07,
      volatility: 0.15
    )
    
    @user.assets.create!(
      name: "Test Asset",
      current_value: 10000,
      asset_category: asset_category
    )
    
    # Test that monthly rate conversion is correct
    annual_rate = @user.total_portfolio_expected_annual_return
    monthly_rate = (1 + annual_rate)**(1.0/12) - 1
    
    # Verify monthly rate compounds back to annual rate
    actual_annual = ((1 + monthly_rate) ** 12) - 1
    
    assert_in_delta annual_rate, actual_annual, 0.00001,
      "Monthly rate should compound back to annual rate"
  end

  test "retirement wealth calculation with mixed asset portfolio" do
    @user = create_test_user
    
    # Create mixed portfolio
    stock_category = AssetCategory.create!(
      name: "Stocks #{@user_counter}", predefined: true, expected_return: 0.08, volatility: 0.17
    )
    bond_category = AssetCategory.create!(
      name: "Bonds #{@user_counter}", predefined: true, expected_return: 0.04, volatility: 0.06
    )
    
    @user.assets.create!(name: "Stock Fund", current_value: 60000, asset_category: stock_category)
    @user.assets.create!(name: "Bond Fund", current_value: 40000, asset_category: bond_category)
    
    # Mock $800 monthly savings
    @user.stub(:disposable_income, 800) do
      @user.stub(:total_monthly_income, 6000) do
        @user.stub(:total_monthly_expenses, 5200) do
          
          # Expected weighted return: (60000 * 0.08 + 40000 * 0.04) / 100000 = 6.4%
          # Assets: $100,000 × (1.064)^30 ≈ $631,872
          # Monthly: $800 × annuity_formula ≈ $706,066
          # Total: ~$1,337,938
          
          wealth = @user.projected_retirement_wealth
          expected_wealth = 1_337_938
          
          assert_in_delta expected_wealth, wealth, 5000,
            "Expected wealth around $1,337,938, got $#{wealth.round}"
        end
      end
    end
  end
end
