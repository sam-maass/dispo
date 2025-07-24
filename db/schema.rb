# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_07_10_201636) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "asset_categories", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.boolean "predefined"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "expected_return", precision: 8, scale: 6
    t.decimal "volatility", precision: 8, scale: 6
    t.index ["user_id"], name: "index_asset_categories_on_user_id"
  end

  create_table "assets", force: :cascade do |t|
    t.string "name"
    t.decimal "current_value", precision: 15, scale: 2
    t.decimal "expected_return", precision: 8, scale: 6
    t.decimal "volatility", precision: 8, scale: 6
    t.text "description"
    t.bigint "asset_category_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["asset_category_id"], name: "index_assets_on_asset_category_id"
    t.index ["user_id"], name: "index_assets_on_user_id"
  end

  create_table "category_expenses", force: :cascade do |t|
    t.bigint "expense_category_id", null: false
    t.bigint "user_id", null: false
    t.decimal "committed_amount", precision: 10, scale: 2, default: "0.0"
    t.decimal "budgeted_amount", precision: 10, scale: 2, default: "0.0"
    t.integer "month"
    t.integer "year"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expense_category_id"], name: "index_category_expenses_on_expense_category_id"
    t.index ["user_id", "expense_category_id", "month", "year"], name: "index_category_expenses_unique", unique: true
    t.index ["user_id"], name: "index_category_expenses_on_user_id"
  end

  create_table "expense_categories", force: :cascade do |t|
    t.string "name"
    t.boolean "is_predefined"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_expense_categories_on_user_id"
  end

  create_table "income_projections", force: :cascade do |t|
    t.bigint "income_source_id", null: false
    t.date "start_date", null: false
    t.date "end_date"
    t.decimal "monthly_amount", precision: 10, scale: 2, null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["income_source_id", "start_date"], name: "index_income_projections_on_income_source_id_and_start_date"
    t.index ["income_source_id"], name: "index_income_projections_on_income_source_id"
    t.index ["start_date", "end_date"], name: "index_income_projections_on_start_date_and_end_date"
  end

  create_table "income_sources", force: :cascade do |t|
    t.string "name"
    t.decimal "monthly_amount", precision: 10, scale: 2
    t.text "description"
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_income_sources_on_user_id"
  end

  create_table "liabilities", force: :cascade do |t|
    t.string "name"
    t.decimal "current_balance", precision: 15, scale: 2
    t.decimal "interest_rate", precision: 8, scale: 6
    t.text "description"
    t.bigint "liability_category_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["liability_category_id"], name: "index_liabilities_on_liability_category_id"
    t.index ["user_id"], name: "index_liabilities_on_user_id"
  end

  create_table "liability_categories", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.boolean "predefined"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_liability_categories_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "preferred_currency", default: "USD", null: false
    t.date "date_of_birth"
    t.integer "retirement_age", default: 65
    t.decimal "discount_rate", precision: 5, scale: 4, default: "0.05", null: false
    t.decimal "risk_aversion_coefficient", precision: 8, scale: 2, default: "3.0"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "asset_categories", "users"
  add_foreign_key "assets", "asset_categories"
  add_foreign_key "assets", "users"
  add_foreign_key "category_expenses", "expense_categories"
  add_foreign_key "category_expenses", "users"
  add_foreign_key "expense_categories", "users"
  add_foreign_key "income_projections", "income_sources"
  add_foreign_key "income_sources", "users"
  add_foreign_key "liabilities", "liability_categories"
  add_foreign_key "liabilities", "users"
  add_foreign_key "liability_categories", "users"
end
