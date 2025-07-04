class UpdateCategoryConstraints < ActiveRecord::Migration[8.0]
  def change
    # Allow null user_id for predefined categories
    change_column_null :asset_categories, :user_id, true
    change_column_null :liability_categories, :user_id, true
  end
end
