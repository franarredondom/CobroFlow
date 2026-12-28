class AddReconciliationAndFollowUp < ActiveRecord::Migration[8.0]
  def change
    create_table :payment_reversals do |t|
      t.references :payment, null: false, foreign_key: true, index: { unique: true }
      t.references :recorded_by, null: false, foreign_key: { to_table: :users }
      t.text :reason, null: false
      t.timestamps
    end

    create_table :bank_movements do |t|
      t.references :company, null: false, foreign_key: true
      t.references :matched_payment, foreign_key: { to_table: :payments }, index: { unique: true }
      t.date :posted_on, null: false
      t.string :reference, null: false
      t.bigint :amount_clp, null: false
      t.string :description, null: false, default: ""
      t.timestamps
    end
    add_index :bank_movements, [:company_id, :reference], unique: true
    add_check_constraint :bank_movements, "amount_clp > 0", name: "positive_bank_movement"
    add_index :bank_movements, [:company_id, :posted_on]

    create_table :collection_contacts do |t|
      t.references :invoice, null: false, foreign_key: true
      t.references :recorded_by, null: false, foreign_key: { to_table: :users }
      t.string :channel, null: false
      t.string :outcome, null: false
      t.text :notes, null: false
      t.date :promise_on
      t.bigint :promise_clp
      t.timestamps
    end
    add_check_constraint :collection_contacts, "promise_clp IS NULL OR promise_clp > 0", name: "positive_collection_promise"
    add_check_constraint :collection_contacts, "channel IN ('phone', 'email', 'other')", name: "valid_collection_channel"
    add_check_constraint :collection_contacts, "outcome IN ('contacted', 'no_response', 'promise', 'dispute')", name: "valid_collection_outcome"
  end
end
