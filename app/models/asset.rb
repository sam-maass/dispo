class Asset < ApplicationRecord
  belongs_to :user
  belongs_to :asset_category

  validates :name, presence: true
  validates :current_value, presence: true, numericality: { greater_than: 0 }
  validates :expected_return, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :volatility, presence: true, numericality: { greater_than_or_equal_to: 0 }

  before_validation :set_category_defaults_if_blank
  after_save :clear_user_financial_cache
  after_destroy :clear_user_financial_cache

  scope :by_category, ->(category) { where(asset_category: category) }
  scope :ordered_by_value, -> { order(current_value: :desc) }
  scope :by_main_category, ->(main_category) { joins(:asset_category).where(asset_categories: { name: main_category_names(main_category) }) }

  def main_category
    self.class.main_category_for_asset_category(asset_category.name)
  end

  def self.main_category_for_asset_category(category_name)
    case category_name
    # Equities (Aktien)
    when "Individual Stocks", "Equity ETFs / Index Funds", "Actively Managed Equity Funds"
      "Equities"
    # Fixed Income (Anleihen / Rentenpapiere)
    when "Bond ETFs / Funds", "Individual Bonds"
      "Fixed Income"
    # Cash & Cash Equivalents (Barmittel & Äquivalente)
    when "Checking Accounts", "High-Yield Savings / Call Money", "Time Deposits / Fixed-Term Deposits", "Money Market Funds"
      "Cash & Cash Equivalents"
    # Real Assets (Sachwerte)
    when "Primary Residence", "Investment Property", "Real Estate Securities (REITs)", "Commodities"
      "Real Assets"
    # Alternative Investments
    when "Cryptocurrencies", "Crowdinvesting / Private Equity"
      "Alternative Investments"
    else
      "Other"
    end
  end

  def self.main_categories
    [ "Equities", "Fixed Income", "Cash & Cash Equivalents", "Real Assets", "Alternative Investments" ]
  end

  def self.main_category_names(main_category)
    case main_category
    when "Equities"
      [ "Individual Stocks", "Equity ETFs / Index Funds", "Actively Managed Equity Funds" ]
    when "Fixed Income"
      [ "Bond ETFs / Funds", "Individual Bonds" ]
    when "Cash & Cash Equivalents"
      [ "Checking Accounts", "High-Yield Savings / Call Money", "Time Deposits / Fixed-Term Deposits", "Money Market Funds" ]
    when "Real Assets"
      [ "Primary Residence", "Investment Property", "Real Estate Securities (REITs)", "Commodities" ]
    when "Alternative Investments"
      [ "Cryptocurrencies", "Crowdinvesting / Private Equity" ]
    else
      [] # Other categories will be determined dynamically
    end
  end

  def formatted_current_value
    "#{user.preferred_currency} #{current_value.to_f.round(2)}"
  end

  def formatted_expected_return
    "#{(expected_return * 100).round(2)}%"
  end

  def formatted_volatility
    "#{(volatility * 100).round(2)}%"
  end

  def expected_monthly_return
    (1 + expected_return)**(1.0/12) - 1
  end

  def formatted_expected_monthly_return
    "#{(expected_monthly_return * 100).round(2)}%"
  end

  def expected_monthly_return_amount
    current_value * expected_monthly_return
  end

  def formatted_expected_monthly_return_amount
    "#{user.preferred_currency} #{expected_monthly_return_amount.to_f.round(2)}"
  end

  private

  def clear_user_financial_cache
    user.clear_financial_cache! if user.present?
  end
  

  def set_category_defaults_if_blank
    if asset_category.present?
      self.expected_return = asset_category.preset_expected_return if expected_return.blank?
      self.volatility = asset_category.preset_volatility if volatility.blank?
    end
  end
end
