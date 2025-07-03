class ExpenseCategory < ApplicationRecord
  belongs_to :user, optional: true
  
  validates :name, presence: true, length: { maximum: 255 }
  validates :is_predefined, inclusion: { in: [true, false] }
  
  scope :predefined, -> { where(is_predefined: true, user_id: nil) }
  scope :custom_for_user, ->(user) { where(is_predefined: false, user: user) }
  scope :available_for_user, ->(user) { where("is_predefined = ? OR user_id = ?", true, user.id) }
end
