class CreateCategoryExpenses < ActiveRecord::Migration[8.0]
  def change
    create_table :category_expenses do |t|
      t.references :expense_category, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.decimal :committed_amount, precision: 10, scale: 2, default: 0
      t.decimal :budgeted_amount, precision: 10, scale: 2, default: 0
      t.integer :month
      t.integer :year

      t.timestamps
    end
    
    add_index :category_expenses, [:user_id, :expense_category_id, :month, :year], 
              unique: true, name: 'index_category_expenses_unique'
  end
end
