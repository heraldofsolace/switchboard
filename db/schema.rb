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

ActiveRecord::Schema[8.1].define(version: 2025_12_15_161602) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "accounts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_accounts_on_slug", unique: true
  end

  create_table "environment_api_keys", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "environment_id", null: false
    t.datetime "last_used_at"
    t.datetime "revoked_at"
    t.string "token", null: false
    t.datetime "updated_at", null: false
    t.index ["environment_id"], name: "index_environment_api_keys_on_environment_id"
    t.index ["revoked_at"], name: "index_environment_api_keys_on_revoked_at"
    t.index ["token"], name: "index_environment_api_keys_on_token", unique: true
  end

  create_table "environment_feature_flags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "enabled", default: false, null: false
    t.bigint "environment_id", null: false
    t.bigint "feature_flag_id", null: false
    t.integer "rollout", default: 0, null: false
    t.datetime "updated_at", null: false
    t.bigint "updated_by_id", null: false
    t.index ["environment_id", "feature_flag_id"], name: "idx_env_feature_flag_uniqueness", unique: true
    t.index ["environment_id"], name: "index_environment_feature_flags_on_environment_id"
    t.index ["feature_flag_id"], name: "index_environment_feature_flags_on_feature_flag_id"
    t.check_constraint "rollout >= 0 AND rollout <= 100", name: "rollout_percentage_check"
  end

  create_table "environments", force: :cascade do |t|
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.string "key", null: false
    t.string "name", null: false
    t.bigint "project_id", null: false
    t.boolean "protected", default: false, null: false
    t.datetime "updated_at", null: false
    t.index ["archived_at"], name: "index_environments_on_archived_at"
    t.index ["project_id", "key"], name: "index_environments_on_project_id_and_key", unique: true
    t.index ["project_id"], name: "index_environments_on_project_id"
  end

  create_table "feature_flags", force: :cascade do |t|
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "key", null: false
    t.bigint "project_id", null: false
    t.datetime "updated_at", null: false
    t.index ["archived_at"], name: "index_feature_flags_on_archived_at"
    t.index ["project_id", "key"], name: "index_feature_flags_on_project_id_and_key", unique: true
    t.index ["project_id"], name: "index_feature_flags_on_project_id"
  end

  create_table "flag_audit_events", force: :cascade do |t|
    t.string "action", null: false
    t.bigint "actor_id", null: false
    t.jsonb "after_state"
    t.jsonb "before_state"
    t.datetime "created_at", null: false
    t.bigint "environment_feature_flag_id", null: false
    t.datetime "updated_at", null: false
    t.index ["action"], name: "index_flag_audit_events_on_action"
    t.index ["created_at"], name: "index_flag_audit_events_on_created_at"
    t.index ["environment_feature_flag_id"], name: "index_flag_audit_events_on_environment_feature_flag_id"
  end

  create_table "flag_rules", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "environment_feature_flag_id", null: false
    t.string "operator", null: false
    t.integer "priority", default: 0, null: false
    t.string "rule_type", null: false
    t.datetime "updated_at", null: false
    t.string "value", null: false
    t.index ["environment_feature_flag_id", "priority"], name: "idx_flag_rules_priority"
    t.index ["environment_feature_flag_id"], name: "index_flag_rules_on_environment_feature_flag_id"
  end

  create_table "projects", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.string "key", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "key"], name: "index_projects_on_account_id_and_key", unique: true
    t.index ["account_id"], name: "index_projects_on_account_id"
  end

  create_table "users", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "confirmation_sent_at"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "unconfirmed_email"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_users_on_account_id"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "environment_api_keys", "environments"
  add_foreign_key "environment_feature_flags", "environments"
  add_foreign_key "environment_feature_flags", "feature_flags"
  add_foreign_key "environment_feature_flags", "users", column: "updated_by_id"
  add_foreign_key "environments", "projects"
  add_foreign_key "feature_flags", "projects"
  add_foreign_key "flag_audit_events", "environment_feature_flags"
  add_foreign_key "flag_audit_events", "users", column: "actor_id"
  add_foreign_key "flag_rules", "environment_feature_flags"
  add_foreign_key "projects", "accounts"
  add_foreign_key "users", "accounts"
end
