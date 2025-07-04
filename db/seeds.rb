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

# Create predefined asset categories
asset_categories = [
  { name: "Stocks", description: "Individual company stocks and equities" },
  { name: "Bonds", description: "Government and corporate bonds" },
  { name: "Index ETFs", description: "Exchange-traded funds tracking market indices" },
  { name: "Mutual Funds", description: "Actively managed investment funds" },
  { name: "Real Estate", description: "Property and real estate investments" },
  { name: "Commodities", description: "Gold, silver, oil, and other commodities" },
  { name: "Cash", description: "Cash and cash equivalents" },
  { name: "Cryptocurrency", description: "Digital currencies and tokens" }
]

asset_categories.each do |category_data|
  AssetCategory.find_or_create_by!(
    name: category_data[:name],
    predefined: true,
    user_id: nil
  ) do |category|
    category.description = category_data[:description]
  end
end

puts "Created #{asset_categories.length} predefined asset categories"

# Create predefined liability categories  
liability_categories = [
  { name: "Mortgage", description: "Home mortgage and property loans" },
  { name: "Credit Cards", description: "Credit card debt and revolving credit" },
  { name: "Student Loans", description: "Educational loans and student debt" },
  { name: "Auto Loans", description: "Vehicle financing and car loans" },
  { name: "Personal Loans", description: "Personal and unsecured loans" },
  { name: "Business Loans", description: "Business credit and commercial loans" },
  { name: "Other Debt", description: "Other miscellaneous debts" }
]

liability_categories.each do |category_data|
  LiabilityCategory.find_or_create_by!(
    name: category_data[:name],
    predefined: true,
    user_id: nil
  ) do |category|
    category.description = category_data[:description]
  end
end

puts "Created #{liability_categories.length} predefined liability categories"
