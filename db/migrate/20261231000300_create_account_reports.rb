# db/migrate/20261231000300_create_account_reports.rb
# frozen_string_literal: true

class CreateAccountReports < ActiveRecord::Migration[8.1]
  def change
    create_table :account_reports do |t|
      t.references :admin_user, null: false, foreign_key: true
      t.string :request_key, null: false
      t.json :fields, null: false
      t.string :region
      t.string :ordering, null: false
      t.string :state, null: false, default: "queued"
      t.text :result
      t.datetime :expires_at, null: false, index: true
      t.timestamps
      t.index %i[admin_user_id request_key], unique: true
    end
  end
end
