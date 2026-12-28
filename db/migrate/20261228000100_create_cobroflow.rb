class CreateCobroflow < ActiveRecord::Migration[8.0]
  def change
    create_table :companies do |t|
      t.string :name, null: false
      t.string :tax_id, null: false
      t.timestamps
    end
    add_index :companies, :tax_id, unique: true
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.timestamps
    end
    add_index :users, :email, unique: true
    create_table :memberships do |t|
      t.references :company, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :role, null: false
      t.timestamps
    end
    add_index :memberships, [:company_id, :user_id], unique: true
    add_check_constraint :memberships, "role IN ('admin', 'analyst', 'viewer')", name: "valid_membership_role"
    create_table :clients do |t|
      t.references :company, null: false, foreign_key: true
      t.string :name, null: false
      t.string :tax_id, null: false
      t.string :email
      t.string :contact_name
      t.integer :payment_terms_days, null: false, default: 30
      t.timestamps
    end
    add_index :clients, [:company_id, :tax_id], unique: true
    add_index :clients, [:company_id, :id], unique: true
    add_check_constraint :clients, "payment_terms_days BETWEEN 0 AND 180", name: "valid_terms"
    create_table :invoices do |t|
      t.references :company, null: false, foreign_key: true
      t.references :client, null: false, foreign_key: true
      t.string :number, null: false
      t.date :issued_on, null: false
      t.date :due_on, null: false
      t.bigint :total_clp, null: false
      t.text :description
      t.datetime :cancelled_at
      t.timestamps
    end
    add_index :invoices, [:company_id, :number], unique: true
    add_index :invoices, [:company_id, :due_on]
    add_foreign_key :invoices, :clients, column: [:company_id, :client_id], primary_key: [:company_id, :id], name: "invoice_client_same_company"
    add_check_constraint :invoices, "total_clp > 0", name: "positive_invoice_total"
    add_check_constraint :invoices, "due_on >= issued_on", name: "valid_invoice_dates"
    create_table :payments do |t|
      t.references :invoice, null: false, foreign_key: true
      t.references :recorded_by, null: false, foreign_key: { to_table: :users }
      t.bigint :amount_clp, null: false
      t.date :paid_on, null: false
      t.string :method, null: false
      t.string :reference, null: false
      t.timestamps
    end
    add_index :payments, [:invoice_id, :reference], unique: true
    add_check_constraint :payments, "amount_clp > 0", name: "positive_payment_amount"
    add_check_constraint :payments, "method IN ('transfer', 'cash', 'other')", name: "valid_payment_method"
    create_table :reminders do |t|
      t.references :invoice, null: false, foreign_key: true
      t.date :scheduled_on, null: false
      t.string :kind, null: false, default: "overdue"
      t.timestamps
    end
    add_index :reminders, [:invoice_id, :scheduled_on, :kind], unique: true
    create_table :audit_events do |t|
      t.references :company, null: false, foreign_key: true
      t.references :actor, foreign_key: { to_table: :users }
      t.string :action, null: false
      t.string :subject_type, null: false
      t.bigint :subject_id, null: false
      t.jsonb :metadata, null: false, default: {}
      t.timestamps
    end
    add_index :audit_events, [:company_id, :created_at]
  end
end
