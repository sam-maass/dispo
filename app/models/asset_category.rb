class AssetCategory < ApplicationRecord
  belongs_to :user, optional: true
  has_many :assets, dependent: :destroy

  validates :name, presence: true, uniqueness: { scope: :user_id }
  validates :expected_return, presence: true, numericality: { greater_than_or_equal_to: 0 }, if: :custom?
  validates :volatility, presence: true, numericality: { greater_than_or_equal_to: 0 }, if: :custom?

  scope :predefined, -> { where(predefined: true) }
  scope :custom, -> { where(predefined: false) }
  scope :for_user, ->(user) { where(user: user) }
  scope :available_for_user, ->(user) { where("predefined = ? OR user_id = ?", true, user.id) }

  def custom?
    !predefined?
  end

  def preset_expected_return
    return expected_return if custom? && expected_return.present?
    
    case name
    # Equities (Aktien)
    when "Individual Stocks"
      0.07   # 7.0% real
    when "Equity ETFs / Index Funds"
      0.06   # 6.0% real
    when "Actively Managed Equity Funds"
      0.05   # 5.0% real
    # Fixed Income (Anleihen / Rentenpapiere)
    when "Bond ETFs / Funds"
      0.025  # 2.5% real
    when "Individual Bonds"
      0.03   # 3.0% real
    # Cash & Cash Equivalents (Barmittel & Äquivalente)
    when "Checking Accounts"
      0.0    # 0.0% real
    when "High-Yield Savings / Call Money"
      0.0    # 0.0% real
    when "Time Deposits / Fixed-Term Deposits"
      0.0    # 0.0% real
    when "Money Market Funds"
      0.0    # 0.0% real
    # Real Assets (Sachwerte)
    when "Primary Residence"
      0.03   # 3.0% real
    when "Investment Property"
      0.045  # 4.5% real
    when "Real Estate Securities (REITs)"
      0.04   # 4.0% real
    when "Commodities"
      0.025  # 2.5% real
    # Alternative Investments
    when "Cryptocurrencies"
      0.075  # 7.5% real
    when "Crowdinvesting / Private Equity"
      0.08   # 8.0% real
    else
      0.04   # Default 4% real
    end
  end

  def preset_volatility
    return volatility if custom? && volatility.present?
    
    case name
    # Equities (Aktien)
    when "Individual Stocks"
      0.17   # 17.0%
    when "Equity ETFs / Index Funds"
      0.16   # 16.0%
    when "Actively Managed Equity Funds"
      0.175  # 17.5%
    # Fixed Income (Anleihen / Rentenpapiere)
    when "Bond ETFs / Funds"
      0.065  # 6.5%
    when "Individual Bonds"
      0.05   # 5.0%
    # Cash & Cash Equivalents (Barmittel & Äquivalente)
    when "Checking Accounts"
      0.0    # 0.0%
    when "High-Yield Savings / Call Money"
      0.0    # 0.0%
    when "Time Deposits / Fixed-Term Deposits"
      0.0    # 0.0%
    when "Money Market Funds"
      0.005  # 0.5%
    # Real Assets (Sachwerte)
    when "Primary Residence"
      0.10   # 10.0%
    when "Investment Property"
      0.12   # 12.0%
    when "Real Estate Securities (REITs)"
      0.14   # 14.0%
    when "Commodities"
      0.26   # 26.0%
    # Alternative Investments
    when "Cryptocurrencies"
      0.70   # 70.0%
    when "Crowdinvesting / Private Equity"
      0.30   # 30.0%
    else
      0.15   # Default 15%
    end
  end

  def self.default_categories
    [
      # Equities (Aktien)
      { name: "Individual Stocks", description: "Individual company stocks (Einzelaktien)" },
      { name: "Equity ETFs / Index Funds", description: "Equity ETFs and index funds (Aktien-ETFs / Indexfonds)" },
      { name: "Actively Managed Equity Funds", description: "Actively managed equity funds (Aktive Aktienfonds)" },
      # Fixed Income (Anleihen / Rentenpapiere)
      { name: "Bond ETFs / Funds", description: "Bond ETFs and funds (Anleihen-ETFs / Rentenfonds)" },
      { name: "Individual Bonds", description: "Individual bonds (Einzelanleihen)" },
      # Cash & Cash Equivalents (Barmittel & Äquivalente)
      { name: "Checking Accounts", description: "Checking accounts (Girokonto)" },
      { name: "High-Yield Savings / Call Money", description: "High-yield savings and call money (Tagesgeld)" },
      { name: "Time Deposits / Fixed-Term Deposits", description: "Time deposits and fixed-term deposits (Festgeld)" },
      { name: "Money Market Funds", description: "Money market funds (Geldmarktfonds)" },
      # Real Assets (Sachwerte)
      { name: "Primary Residence", description: "Primary residence (Eigenheim)" },
      { name: "Investment Property", description: "Investment property (Anlageimmobilien)" },
      { name: "Real Estate Securities (REITs)", description: "Real estate securities and REITs" },
      { name: "Commodities", description: "Commodities (Rohstoffe)" },
      # Alternative Investments
      { name: "Cryptocurrencies", description: "Cryptocurrencies (Kryptowährungen)" },
      { name: "Crowdinvesting / Private Equity", description: "Crowdinvesting and private equity" }
    ]
  end
end