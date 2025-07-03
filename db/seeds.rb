# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Create predefined expense categories
predefined_categories = [
  "Housing (Rent/Mortgage)",
  "Utilities (Electric, Gas, Water)",
  "Groceries",
  "Transportation",
  "Insurance",
  "Healthcare",
  "Dining Out",
  "Entertainment",
  "Shopping",
  "Subscriptions",
  "Personal Care",
  "Education",
  "Savings",
  "Debt Payments",
  "Miscellaneous"
]

predefined_categories.each do |category_name|
  ExpenseCategory.find_or_create_by!(
    name: category_name,
    is_predefined: true,
    user_id: nil
  )
end

puts "Created #{predefined_categories.length} predefined expense categories"
