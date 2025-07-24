class IncomeSource < ApplicationRecord
  belongs_to :user
  
  validates :name, presence: true, length: { maximum: 255 }
  validates :monthly_amount, presence: true, numericality: { greater_than: 0 }
  validates :description, length: { maximum: 1000 }, allow_blank: true

  after_save :clear_user_financial_cache
  after_destroy :clear_user_financial_cache

  private

  def clear_user_financial_cache
    user.clear_financial_cache! if user.present?
  end
end
