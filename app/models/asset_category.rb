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
    when "Stocks"
      0.10  # 10%
    when "Bonds"
      0.04  # 4%
    when "Index ETFs"
      0.08  # 8%
    when "Mutual Funds"
      0.07  # 7%
    when "Real Estate"
      0.06  # 6%
    when "Commodities"
      0.05  # 5%
    when "Cash"
      0.02  # 2%
    when "Cryptocurrency"
      0.15  # 15%
    else
      0.06  # Default 6%
    end
  end

  def preset_volatility
    return volatility if custom? && volatility.present?
    
    case name
    when "Stocks"
      0.20  # 20%
    when "Bonds"
      0.05  # 5%
    when "Index ETFs"
      0.15  # 15%
    when "Mutual Funds"
      0.18  # 18%
    when "Real Estate"
      0.12  # 12%
    when "Commodities"
      0.25  # 25%
    when "Cash"
      0.01  # 1%
    when "Cryptocurrency"
      0.60  # 60%
    else
      0.15  # Default 15%
    end
  end

  def self.default_categories
    [
      { name: "Stocks", description: "Individual company stocks and equities" },
      { name: "Bonds", description: "Government and corporate bonds" },
      { name: "Index ETFs", description: "Exchange-traded funds tracking market indices" },
      { name: "Mutual Funds", description: "Actively managed investment funds" },
      { name: "Real Estate", description: "Property and real estate investments" },
      { name: "Commodities", description: "Gold, silver, oil, and other commodities" },
      { name: "Cash", description: "Cash and cash equivalents" },
      { name: "Cryptocurrency", description: "Digital currencies and tokens" }
    ]
  end
end