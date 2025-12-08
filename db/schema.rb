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

ActiveRecord::Schema[8.1].define(version: 2025_12_08_204528) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "categories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "children", force: :cascade do |t|
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.date "date_of_birth"
    t.string "first_name"
    t.string "last_name"
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_children_on_client_id"
  end

  create_table "clients", force: :cascade do |t|
    t.string "address"
    t.string "city"
    t.string "contact_preference"
    t.datetime "created_at", null: false
    t.text "current_needs"
    t.string "email"
    t.string "first_name"
    t.boolean "has_home_church"
    t.boolean "interested_in_our_congregation"
    t.boolean "is_pregnant"
    t.string "last_name"
    t.string "phone"
    t.string "referral_source"
    t.string "state"
    t.datetime "updated_at", null: false
    t.string "zip"
    t.index ["first_name", "last_name", "phone"], name: "index_clients_on_name_and_phone", unique: true
  end

  create_table "items", force: :cascade do |t|
    t.boolean "available"
    t.bigint "category_id", null: false
    t.datetime "created_at", null: false
    t.integer "default_amount"
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_items_on_category_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.boolean "admin", default: false, null: false
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.string "name", null: false
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  create_table "visit_items", force: :cascade do |t|
    t.integer "amount"
    t.datetime "created_at", null: false
    t.bigint "item_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "visit_id", null: false
    t.index ["item_id"], name: "index_visit_items_on_item_id"
    t.index ["visit_id"], name: "index_visit_items_on_visit_id"
  end

  create_table "visits", force: :cascade do |t|
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.date "date"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["client_id"], name: "index_visits_on_client_id"
    t.index ["user_id"], name: "index_visits_on_user_id"
  end

  add_foreign_key "children", "clients"
  add_foreign_key "items", "categories"
  add_foreign_key "sessions", "users"
  add_foreign_key "visit_items", "items"
  add_foreign_key "visit_items", "visits"
  add_foreign_key "visits", "clients"
  add_foreign_key "visits", "users"
end
