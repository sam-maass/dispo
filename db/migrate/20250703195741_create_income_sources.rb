class CreateIncomeSources < ActiveRecord::Migration[8.0]
  def change
    create_table :income_sources do |t|
      t.string :name
      t.decimal :monthly_amount, precision: 10, scale: 2
      t.text :description
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
