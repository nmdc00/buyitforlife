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

ActiveRecord::Schema[8.1].define(version: 2026_01_24_220000) do
  create_table "brands", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.string "slug", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_brands_on_name", unique: true
    t.index ["slug"], name: "index_brands_on_slug", unique: true
  end

  create_table "events", force: :cascade do |t|
    t.integer "brand_id", null: false
    t.integer "confidence_score"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "kind", null: false
    t.date "occurred_on"
    t.integer "product_id"
    t.string "source_url"
    t.datetime "updated_at", null: false
    t.index ["brand_id"], name: "index_events_on_brand_id"
    t.index ["product_id"], name: "index_events_on_product_id"
  end

  create_table "evidences", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "kind", null: false
    t.integer "report_id", null: false
    t.datetime "updated_at", null: false
    t.string "url"
    t.index ["report_id"], name: "index_evidences_on_report_id"
  end

  create_table "products", force: :cascade do |t|
    t.integer "brand_id", null: false
    t.string "category"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.string "slug", null: false
    t.datetime "updated_at", null: false
    t.index ["brand_id", "slug"], name: "index_products_on_brand_id_and_slug", unique: true
    t.index ["brand_id"], name: "index_products_on_brand_id"
  end

  create_table "reports", force: :cascade do |t|
    t.text "body_excerpt"
    t.integer "brand_id", null: false
    t.integer "confidence_score"
    t.string "country"
    t.datetime "created_at", null: false
    t.date "failure_date"
    t.string "permalink"
    t.integer "product_id"
    t.date "purchase_date"
    t.json "raw_data"
    t.datetime "reported_at"
    t.integer "source_id"
    t.string "status"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["brand_id", "product_id", "reported_at"], name: "index_reports_on_brand_id_and_product_id_and_reported_at"
    t.index ["brand_id"], name: "index_reports_on_brand_id"
    t.index ["country"], name: "index_reports_on_country"
    t.index ["product_id"], name: "index_reports_on_product_id"
    t.index ["reported_at"], name: "index_reports_on_reported_at"
    t.index ["source_id"], name: "index_reports_on_source_id"
  end

  create_table "sources", force: :cascade do |t|
    t.string "author"
    t.datetime "created_at", null: false
    t.datetime "created_at_source"
    t.string "external_id"
    t.json "metadata"
    t.string "source_type", null: false
    t.datetime "updated_at", null: false
    t.string "url"
    t.index ["source_type", "external_id"], name: "index_sources_on_source_type_and_external_id", unique: true
  end

  add_foreign_key "events", "brands"
  add_foreign_key "events", "products"
  add_foreign_key "evidences", "reports"
  add_foreign_key "products", "brands"
  add_foreign_key "reports", "brands"
  add_foreign_key "reports", "products"
  add_foreign_key "reports", "sources"
end
