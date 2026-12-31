# app/models/integration_receipt.rb
# frozen_string_literal: true

class IntegrationReceipt < ApplicationRecord
  belongs_to :admin_user

  # Delays use a logical clock. A timeout and a transient outage use exponential
  # backoff. The rate-limited response overrides it with provider Retry-After.
  DELAYS = { "timeout" => [ 1, 2 ], "transient" => [ 1 ], "rate_limit" => [ 30 ] }.freeze
  SCENARIOS = DELAYS.keys + %w[permanent duplicate out_of_order]
  validates :scenario, inclusion: { in: SCENARIOS }
  validates :request_key, format: { with: /\A[0-9a-f-]{36}\z/ }

  def self.start!(owner:, scenario:, key:)
    Operations::DatabaseRetry.call do
      owner.with_lock do
        find_or_create_by!(admin_user: owner, request_key: key, scenario:) do |receipt|
          receipt.record_attempt
        end
      end
    end
  end

  def record_attempt
    self.attempt += 1
    if scenario == "permanent"
      log_event("Rejected · invalid payload. Correct the source and start a new run.")
      self.state = "rejected"
    elsif (delay = DELAYS.fetch(scenario, [])[attempt - 1])
      self.retry_at = tick + delay
      self.state = "waiting"
      log_event("#{scenario.humanize} · #{scenario == 'rate_limit' ? 'Retry-After' : 'backoff'} #{delay}s")
    else
      self.retry_at = nil
      self.state = "delivered"
      sequences = { "duplicate" => [ 1, 1 ], "out_of_order" => [ 2, 1 ] }
      sequences.fetch(scenario, [ 1 ]).each { |sequence| receive(sequence) }
    end
  end

  def recover!(step:, expected_attempt:)
    Operations::DatabaseRetry.call do
      with_lock do
        next unless state == "waiting" && expected_attempt == attempt.to_s

        if step == "advance" && tick < retry_at
          self.tick = retry_at
          log_event("Retry window opened")
        elsif step == "retry" && tick >= retry_at
          record_attempt
        else
          next
        end
        save!
      end
    end
  end

  private

  def receive(sequence)
    if sequence <= last_sequence
      log_event("Ignored #{sequence == last_sequence ? 'duplicate' : 'older'} webhook #{sequence}")
    else
      self.last_sequence = sequence
      log_event("Applied webhook #{sequence}")
    end
  end

  def log_event(message)
    self.events = events + [ "T+#{tick}s · attempt #{attempt} · #{message}" ]
  end
end
