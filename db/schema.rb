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

ActiveRecord::Schema[8.1].define(version: 2026_05_20_101458) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "hospitals", force: :cascade do |t|
    t.string "city"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "state"
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_hospitals_on_name"
  end

  create_table "reviews", force: :cascade do |t|
    t.text "body"
    t.datetime "created_at", null: false
    t.bigint "hospital_id", null: false
    t.integer "rating", null: false
    t.bigint "role_id", null: false
    t.bigint "unit_id"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["hospital_id", "rating"], name: "index_reviews_on_hospital_id_and_rating"
    t.index ["hospital_id"], name: "index_reviews_on_hospital_id"
    t.index ["role_id"], name: "index_reviews_on_role_id"
    t.index ["unit_id"], name: "index_reviews_on_unit_id"
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "roles", force: :cascade do |t|
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_roles_on_code", unique: true
  end

  create_table "units", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "hospital_id", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["hospital_id", "name"], name: "index_units_on_hospital_id_and_name", unique: true
    t.index ["hospital_id"], name: "index_units_on_hospital_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.bigint "hospital_id"
    t.string "name"
    t.bigint "role_id"
    t.datetime "updated_at", null: false
    t.integer "verification_status", default: 0, null: false
    t.datetime "verified_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["hospital_id"], name: "index_users_on_hospital_id"
    t.index ["role_id"], name: "index_users_on_role_id"
  end

  create_table "verification_submissions", force: :cascade do |t|
    t.float "confidence_score"
    t.datetime "created_at", null: false
    t.text "notes"
    t.datetime "reviewed_at"
    t.string "reviewer_action"
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_verification_submissions_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "reviews", "hospitals"
  add_foreign_key "reviews", "roles"
  add_foreign_key "reviews", "units"
  add_foreign_key "reviews", "users"
  add_foreign_key "units", "hospitals"
  add_foreign_key "users", "hospitals"
  add_foreign_key "users", "roles"
  add_foreign_key "verification_submissions", "users"
end
