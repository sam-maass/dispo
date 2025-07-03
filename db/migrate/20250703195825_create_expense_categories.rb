class CreateExpenseCategories < ActiveRecord::Migration[8.0]
  def change
    create_table :expense_categories do |t|
      t.string :name
      t.boolean :is_predefined
      t.references :user, null: true, foreign_key: true

      t.timestamps
    end
  end
end
