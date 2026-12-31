# app/models/architecture_decision.rb
# frozen_string_literal: true

class ArchitectureDecision < ApplicationRecord
  FIELDS = %i[title context direction alternatives consequences invariants evidence implementation tests documentation].freeze
  belongs_to :admin_user
  belongs_to :predecessor, class_name: "ArchitectureDecision", optional: true
  belongs_to :dependency, class_name: "ArchitectureDecision", optional: true
  has_many :dependents, class_name: "ArchitectureDecision", foreign_key: :dependency_id
  validates(*FIELDS, presence: true, length: { maximum: 500 })
  validates :title, length: { maximum: 90 }

  def accept!
    with_lock do
      raise ActiveRecord::RecordNotSaved unless state == "proposed"
      if dependency_id && (dependency_id == predecessor_id || dependency.reload.state != "accepted")
        raise ActiveRecord::RecordNotSaved
      end

      if predecessor_id
        prior = predecessor.lock!
        raise ActiveRecord::RecordNotSaved unless prior.state == "accepted"

        prior.update!(state: "superseded")
      end
      update!(state: "accepted", accepted_at: Time.current)
    end
  end
end
