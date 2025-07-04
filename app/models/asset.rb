class Asset < ApplicationRecord
  belongs_to :user
  belongs_to :asset_category

  validates :name, presence: true
  validates :current_value, presence: true, numericality: { greater_than: 0 }
  
  before_save :set_category_defaults

  scope :by_category, ->(category) { where(asset_category: category) }
  scope :ordered_by_value, -> { order(current_value: :desc) }

  def formatted_current_value
    "#{user.preferred_currency} #{current_value.to_f.round(2)}"
  end

  def formatted_expected_return
    "#{(expected_return * 100).round(2)}%"
  end

  def formatted_volatility
    "#{(volatility * 100).round(2)}%"
  end

  private

  def set_category_defaults
    if asset_category.present?
      self.expected_return = asset_category.preset_expected_return
      self.volatility = asset_category.preset_volatility
    end
  end
end