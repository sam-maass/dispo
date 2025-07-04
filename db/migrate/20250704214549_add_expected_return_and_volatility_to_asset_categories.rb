class AddExpectedReturnAndVolatilityToAssetCategories < ActiveRecord::Migration[8.0]
  def change
    add_column :asset_categories, :expected_return, :decimal, precision: 8, scale: 6
    add_column :asset_categories, :volatility, :decimal, precision: 8, scale: 6
  end
end
