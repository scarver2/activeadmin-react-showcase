# db/migrate/20261231000200_create_architecture_decisions.rb
# frozen_string_literal: true

class CreateArchitectureDecisions < ActiveRecord::Migration[8.1]
  def change
    create_table :architecture_decisions do |t|
      t.references :admin_user, null: false, foreign_key: true
      t.references :predecessor, foreign_key: { to_table: :architecture_decisions }
      t.references :dependency, foreign_key: { to_table: :architecture_decisions }
      t.string :state, null: false, default: "proposed"
      %i[title context direction alternatives consequences invariants evidence implementation tests documentation].each do |field|
        t.text field, null: false
      end
      t.datetime :accepted_at
      t.timestamps
    end
  end
end
