class CategoryExpense < ApplicationRecord
  belongs_to :expense_category
  belongs_to :user
  
  validates :committed_amount, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :budgeted_amount, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :month, presence: true, inclusion: { in: 1..12 }
  validates :year, presence: true, numericality: { greater_than: 1900 }
  validates :user_id, uniqueness: { scope: [:expense_category_id, :month, :year] }
  
  def total_amount
    committed_amount + budgeted_amount
  end
  
  scope :for_month, ->(month, year) { where(month: month, year: year) }

  after_save :clear_user_financial_cache
  after_destroy :clear_user_financial_cache

  private

  def clear_user_financial_cache
    user.clear_financial_cache! if user.present?
  end
end
