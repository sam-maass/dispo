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
      0.07   # 7.0% real (range: 5.0-7.5% across U.S./Global)
    when "Bonds"
      0.025  # 2.5% real (range: 1.5-3.5% across Gov/Corporate)
    when "Index ETFs"
      0.06   # 6.0% real (range: 5.5-6.5% global equity)
    when "Mutual Funds"
      0.05   # 5.0% real (range: 4.5-5.5% actively managed)
    when "Real Estate"
      0.045  # 4.5% real (range: 3.5-5.5% direct residential)
    when "Commodities"
      0.025  # 2.5% real (range: -0.5-4.5% across Gold/Silver/Oil)
    when "Cash"
      0.005  # 0.5% real (range: 0.0-1.0% T-Bills/equivalents)
    when "Cryptocurrency"
      0.075  # 7.5% real (range: 2.5-12.5% highly speculative)
    else
      0.04   # Default 4% real
    end
  end

  def preset_volatility
    return volatility if custom? && volatility.present?
    
    case name
    when "Stocks"
      0.17   # 17.0% (range: 15.0-19.0% across U.S./Global)
    when "Bonds"
      0.065  # 6.5% (range: 5.0-8.0% across Gov/Corporate)
    when "Index ETFs"
      0.16   # 16.0% (range: 15.0-17.0% global equity)
    when "Mutual Funds"
      0.175  # 17.5% (range: 16.0-19.0% actively managed)
    when "Real Estate"
      0.12   # 12.0% (range: 10.0-14.0% direct residential)
    when "Commodities"
      0.26   # 26.0% (range: 15.0-45.0% across Gold/Silver/Oil)
    when "Cash"
      0.005  # 0.5% (less than 1.0%)
    when "Cryptocurrency"
      0.70   # 70.0% (range: 60.0-80.0% highly volatile)
    else
      0.15   # Default 15%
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