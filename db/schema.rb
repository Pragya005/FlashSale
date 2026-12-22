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

ActiveRecord::Schema[8.1].define(version: 2026_12_22_051600) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "deals", force: :cascade do |t|
    t.string "title", null: false
    t.string "permalink", null: false
    t.text "description", null: false
    t.decimal "price", null: false
    t.decimal "discounted_price", null: false
    t.integer "quantity", default: 0, null: false
    t.string "status", default: "draft", null: false
    t.decimal "tax_percentage", precision: 5, scale: 2, default: "0.0", null: false
    t.datetime "publishes_at", precision: nil, null: false
    t.boolean "publishable", default: false
    t.datetime "expires_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["permalink"], name: "index_deals_on_permalink", unique: true
    t.index ["publishable"], name: "index_deals_on_publishable"
    t.index ["publishes_at"], name: "index_deals_on_publishes_at"
    t.index ["status"], name: "index_deals_on_status"
    t.index ["title"], name: "index_deals_on_title"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.string "role", default: "customer", null: false
    t.string "auth_token", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "verified_at", precision: nil
    t.datetime "verification_sent_at", precision: nil
    t.index ["auth_token"], name: "index_users_on_auth_token", unique: true
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "sessions", "users"
end
