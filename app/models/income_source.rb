class IncomeSource < ApplicationRecord
  belongs_to :user
  
  validates :name, presence: true, length: { maximum: 255 }
  validates :monthly_amount, presence: true, numericality: { greater_than: 0 }
  validates :description, length: { maximum: 1000 }, allow_blank: true
end
