# spec/requests/decision_ledger_spec.rb
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Decision ledger" do
  it "scopes decisions, traces impact and rejects conflicting replacements" do
    sign_in create(:admin_user)
    fields = ArchitectureDecision::FIELDS.index_with(&:to_s)
    post admin_decision_ledger_propose_path, params: fields.merge(state: "accepted")
    prior = ArchitectureDecision.sole
    expect(prior.state).to eq("proposed")
    post admin_decision_ledger_accept_path, params: { decision: prior.id }
    post admin_decision_ledger_propose_path, params: fields.merge(dependency: prior.id, title: "Worker")
    dependent = ArchitectureDecision.last
    dependent.accept!
    2.times { post admin_decision_ledger_propose_path, params: fields.merge(predecessor: prior.id) }
    first, second = ArchitectureDecision.last(2)
    first.accept!
    expect(prior.reload.state).to eq("superseded")
    expect { second.accept! }.to raise_error(ActiveRecord::RecordNotSaved)
    get admin_decision_ledger_path
    expect(response.body).to include("Impact review", "Worker · implementation")
    reset!
    sign_in create(:admin_user)
    post admin_decision_ledger_accept_path, params: { decision: second.id }
    expect(response).to have_http_status(:not_found)
    reset!
    sign_in create(:admin_user)
    post admin_decision_ledger_propose_path, params: fields.merge(dependency: first.id)
    expect(response).to have_http_status(:not_found)
  end
end
