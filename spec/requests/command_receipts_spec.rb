# spec/requests/command_receipts_spec.rb
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Command receipts" do
  let(:admin) { create(:admin_user) }
  let(:request_id) { SecureRandom.uuid }

  before { sign_in admin }

  def execute(command, identity = request_id)
    post admin_command_palette_execute_path, params: { command:, request_id: identity, confirmed: "yes" }
  end

  it "recovers a durable command after resubmission, cancellation and retry" do
    get "/admin/global-search", params: { query: "Run account summary" }
    expect(response.parsed_body["results"]).to include(include("id" => "run:summary"))
    expect { 2.times { execute("run:summary") } }.to change(Operation, :count).by(1)
    original = admin.operations.sole
    follow_redirect!
    expect(response.body).to include("Command receipt", original.public_id, "Review cancel")
    execute("cancel:#{original.id}")
    expect(original.reload.state).to eq("cancelled")
    get "/admin/global-search", params: { query: "Retry operation" }
    expect(response.parsed_body["results"]).to include(include("id" => "retry:#{original.id}"))
    expect { 2.times { execute("retry:#{original.id}") } }.to change(Operation, :count).by(1)
    child = original.retries.sole
    DemoOperationJob.perform_now(child.id)
    get admin_live_jobs_path(operation_id: child.public_id)
    expect(response.body).to include("Previous receipt", "Operation completed", "100%")
  end

  it "rejects stale, malformed and foreign commands" do
    other = create(:operation, state: "completed")
    active = create(:operation, admin_user: admin)
    expect do
      execute("retry:#{other.id}")
      execute("retry:#{active.id}")
      execute("run:unlisted")
      execute("run:summary", "")
    end.not_to change(Operation, :count)
    expect(response).to have_http_status(:bad_request)
    get admin_live_jobs_path(operation_id: other.public_id)
    expect(response).to have_http_status(:not_found)
  end
end
