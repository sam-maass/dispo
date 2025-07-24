class Liability < ApplicationRecord
  belongs_to :user
  belongs_to :liability_category

  validates :name, presence: true
  validates :current_balance, presence: true, numericality: { greater_than: 0 }
  validates :interest_rate, presence: true, numericality: { greater_than_or_equal_to: 0 }

  scope :by_category, ->(category) { where(liability_category: category) }
  scope :ordered_by_balance, -> { order(current_balance: :desc) }

  def formatted_current_balance
    "#{user.preferred_currency} #{current_balance.to_f.round(2)}"
  end

  def formatted_interest_rate
    "#{(interest_rate * 100).round(2)}%"
  end

  after_save :clear_user_financial_cache
  after_destroy :clear_user_financial_cache

  private

  def clear_user_financial_cache
    user.clear_financial_cache! if user.present?
  end
end
