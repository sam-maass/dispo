class CreateLiabilityCategories < ActiveRecord::Migration[8.0]
  def change
    create_table :liability_categories do |t|
      t.string :name
      t.text :description
      t.boolean :predefined
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
