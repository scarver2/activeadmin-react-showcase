# spec/requests/integration_lab_spec.rb
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Synthetic deliveries" do
  let(:owner) { create(:admin_user) }
  let(:key) { SecureRandom.uuid }

  it "honors backoff, drops stale retries and scopes receipts" do
    sign_in owner
    post admin_integration_lab_simulate_path, params: { scenario: "unsafe", request_key: key }
    expect(response).to have_http_status(:unprocessable_content)
    2.times { post admin_integration_lab_simulate_path, params: { scenario: "timeout", request_key: key } }
    receipt = IntegrationReceipt.sole
    follow_redirect!
    expect(response.body).to include("Advance clock to 1s")
    %w[retry advance retry advance retry].each do |step|
      post admin_integration_lab_recover_path, params: { receipt: receipt.id, attempt: 1, step: }
    end
    expect(receipt.reload).to have_attributes(attempt: 2, tick: 1, retry_at: 3)
    %w[advance retry].each { |step| receipt.recover!(step:, expected_attempt: "2") }
    expect(receipt.reload.state).to eq("delivered")
    reset!
    sign_in create(:admin_user)
    get admin_integration_lab_path
    expect(response).to have_http_status(:ok)
    get admin_integration_lab_path(receipt: receipt.id)
    expect(response).to have_http_status(:not_found)
    post admin_integration_lab_recover_path, params: { receipt: receipt.id, step: "retry", attempt: 3 }
    expect(response).to have_http_status(:not_found)
  end

  it "rejects permanent failures and deduplicates webhook sequences" do
    { "permanent" => "Rejected", "duplicate" => "Ignored duplicate", "out_of_order" => "Ignored older", "transient" => "backoff" }.each do |scenario, message|
      receipt = IntegrationReceipt.start!(owner:, scenario:, key:)
      expect(receipt.events.last).to include(message)
      expect(receipt.events.grep(/Applied/).size).to be <= 1
    end
  end

  it "serializes duplicate operator recovery", database_cleaner: :truncation do
    receipt = IntegrationReceipt.start!(owner:, scenario: "rate_limit", key:)
    receipt.recover!(step: "advance", expected_attempt: "1")
    threads = 3.times.map do
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          IntegrationReceipt.find(receipt.id).recover!(step: "retry", expected_attempt: "1")
        end
      end
    end
    threads.each(&:value)
    expect(receipt.reload.events.grep(/Applied/).size).to eq(1)
    expect(receipt.attempt).to eq(2)
  end
end
