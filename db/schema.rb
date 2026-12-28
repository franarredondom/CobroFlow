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

ActiveRecord::Schema[8.0].define(version: 2026_12_28_000100) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "audit_events", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "actor_id"
    t.string "action", null: false
    t.string "subject_type", null: false
    t.bigint "subject_id", null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["actor_id"], name: "index_audit_events_on_actor_id"
    t.index ["company_id", "created_at"], name: "index_audit_events_on_company_id_and_created_at"
    t.index ["company_id"], name: "index_audit_events_on_company_id"
  end

  create_table "clients", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "name", null: false
    t.string "tax_id", null: false
    t.string "email"
    t.string "contact_name"
    t.integer "payment_terms_days", default: 30, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "id"], name: "index_clients_on_company_id_and_id", unique: true
    t.index ["company_id", "tax_id"], name: "index_clients_on_company_id_and_tax_id", unique: true
    t.index ["company_id"], name: "index_clients_on_company_id"
    t.check_constraint "payment_terms_days >= 0 AND payment_terms_days <= 180", name: "valid_terms"
  end

  create_table "companies", force: :cascade do |t|
    t.string "name", null: false
    t.string "tax_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tax_id"], name: "index_companies_on_tax_id", unique: true
  end

  create_table "invoices", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "client_id", null: false
    t.string "number", null: false
    t.date "issued_on", null: false
    t.date "due_on", null: false
    t.bigint "total_clp", null: false
    t.text "description"
    t.datetime "cancelled_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_invoices_on_client_id"
    t.index ["company_id", "due_on"], name: "index_invoices_on_company_id_and_due_on"
    t.index ["company_id", "number"], name: "index_invoices_on_company_id_and_number", unique: true
    t.index ["company_id"], name: "index_invoices_on_company_id"
    t.check_constraint "due_on >= issued_on", name: "valid_invoice_dates"
    t.check_constraint "total_clp > 0", name: "positive_invoice_total"
  end

  create_table "memberships", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "user_id", null: false
    t.string "role", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "user_id"], name: "index_memberships_on_company_id_and_user_id", unique: true
    t.index ["company_id"], name: "index_memberships_on_company_id"
    t.index ["user_id"], name: "index_memberships_on_user_id"
    t.check_constraint "role::text = ANY (ARRAY['admin'::character varying, 'analyst'::character varying, 'viewer'::character varying]::text[])", name: "valid_membership_role"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "invoice_id", null: false
    t.bigint "recorded_by_id", null: false
    t.bigint "amount_clp", null: false
    t.date "paid_on", null: false
    t.string "method", null: false
    t.string "reference", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invoice_id", "reference"], name: "index_payments_on_invoice_id_and_reference", unique: true
    t.index ["invoice_id"], name: "index_payments_on_invoice_id"
    t.index ["recorded_by_id"], name: "index_payments_on_recorded_by_id"
    t.check_constraint "amount_clp > 0", name: "positive_payment_amount"
    t.check_constraint "method::text = ANY (ARRAY['transfer'::character varying, 'cash'::character varying, 'other'::character varying]::text[])", name: "valid_payment_method"
  end

  create_table "reminders", force: :cascade do |t|
    t.bigint "invoice_id", null: false
    t.date "scheduled_on", null: false
    t.string "kind", default: "overdue", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invoice_id", "scheduled_on", "kind"], name: "index_reminders_on_invoice_id_and_scheduled_on_and_kind", unique: true
    t.index ["invoice_id"], name: "index_reminders_on_invoice_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "audit_events", "companies"
  add_foreign_key "audit_events", "users", column: "actor_id"
  add_foreign_key "clients", "companies"
  add_foreign_key "invoices", "clients"
  add_foreign_key "invoices", "clients", column: ["company_id", "client_id"], primary_key: ["company_id", "id"], name: "invoice_client_same_company"
  add_foreign_key "invoices", "companies"
  add_foreign_key "memberships", "companies"
  add_foreign_key "memberships", "users"
  add_foreign_key "payments", "invoices"
  add_foreign_key "payments", "users", column: "recorded_by_id"
  add_foreign_key "reminders", "invoices"
end
