class LiabilityCategory < ApplicationRecord
  belongs_to :user, optional: true
  has_many :liabilities, dependent: :destroy

  validates :name, presence: true, uniqueness: { scope: :user_id }
  validates :description, presence: true

  scope :predefined, -> { where(predefined: true) }
  scope :custom, -> { where(predefined: false) }
  scope :for_user, ->(user) { where(user: user) }
  scope :available_for_user, ->(user) { where("predefined = ? OR user_id = ?", true, user.id) }

  def custom?
    !predefined?
  end

  def self.default_categories
    [
      { name: "Mortgage", description: "Home mortgage and property loans" },
      { name: "Credit Cards", description: "Credit card debt and revolving credit" },
      { name: "Student Loans", description: "Educational loans and student debt" },
      { name: "Auto Loans", description: "Vehicle financing and car loans" },
      { name: "Personal Loans", description: "Personal and unsecured loans" },
      { name: "Business Loans", description: "Business credit and commercial loans" },
      { name: "Other Debt", description: "Other miscellaneous debts" }
    ]
  end
end
