class AddRiskAversionCoefficientToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :risk_aversion_coefficient, :decimal, precision: 8, scale: 2, default: 3.0
  end
end
