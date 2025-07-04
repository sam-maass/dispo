class CreateLiabilities < ActiveRecord::Migration[8.0]
  def change
    create_table :liabilities do |t|
      t.string :name
      t.decimal :current_balance, precision: 15, scale: 2
      t.decimal :interest_rate, precision: 8, scale: 6
      t.text :description
      t.references :liability_category, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
