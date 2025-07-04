class CreateAssets < ActiveRecord::Migration[8.0]
  def change
    create_table :assets do |t|
      t.string :name
      t.decimal :current_value, precision: 15, scale: 2
      t.decimal :expected_return, precision: 8, scale: 6
      t.decimal :volatility, precision: 8, scale: 6
      t.text :description
      t.references :asset_category, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
