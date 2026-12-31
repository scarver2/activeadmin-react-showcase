# db/migrate/20261231000100_create_integration_receipts.rb
# frozen_string_literal: true

class CreateIntegrationReceipts < ActiveRecord::Migration[8.1]
  def change
    create_table :integration_receipts do |t|
      t.references :admin_user, null: false, foreign_key: { on_delete: :cascade }
      t.string :request_key, null: false
      t.string :scenario, null: false
      t.string :state, null: false
      t.integer :attempt, null: false, default: 0
      t.integer :tick, null: false, default: 0
      t.integer :retry_at
      t.integer :last_sequence, null: false, default: 0
      t.json :events, null: false, default: []
      t.timestamps
      t.index [ :admin_user_id, :scenario, :request_key ], unique: true
    end
  end
end
