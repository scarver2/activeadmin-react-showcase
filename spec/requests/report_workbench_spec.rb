# spec/requests/report_workbench_spec.rb
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Report workbench" do
  include ActiveJob::TestHelper
  include ActiveSupport::Testing::TimeHelpers

  it "limits projections, serializes once and authorizes expiring downloads" do
    owner = create(:admin_user)
    sign_in owner
    create(:account, name: " =SUM(1,2)", region: "East")
    args = { fields: %w[name], request_key: SecureRandom.uuid, region: "East" }
    get admin_report_workbench_path, params: args
    expect(response.body).to include("SUM")
    post admin_report_workbench_generate_path, params: args.merge(fields: %w[id])
    expect(response).to have_http_status(:unprocessable_content)
    perform_enqueued_jobs do
      2.times { post admin_report_workbench_generate_path, params: args }
    end
    report = AccountReport.sole
    expect(report.state).to eq("ready")
    token = report.signed_id(purpose: :report_download, expires_in: 15.minutes)
    get admin_report_workbench_download_path(token:)
    expect(CSV.parse(response.body)).to eq([ [ "name" ], [ "' =SUM(1,2)" ] ])
    reset!
    sign_in create(:admin_user)
    get admin_report_workbench_download_path(token:)
    expect(response).to have_http_status(:not_found)
    reset!
    sign_in owner
    travel 16.minutes do
      get admin_report_workbench_download_path(token:)
      expect(response).to have_http_status(:not_found)
      expect { ExpireReportsJob.perform_now }.to change(AccountReport, :count).by(-1)
    end
  end

  [ :rejected, :raised ].each do |failure|
    it "reports a #{failure} enqueue, deduplicates the key and permits a new export" do
      sign_in create(:admin_user)
      args = { fields: %w[name], request_key: SecureRandom.uuid }
      if failure == :raised
        allow(AccountReportJob).to receive(:perform_later).and_raise(ActiveJob::EnqueueError, "unavailable")
      else
        allow(AccountReportJob).to receive(:perform_later).and_return(false)
      end

      2.times do
        post admin_report_workbench_generate_path, params: args
        expect(response).to have_http_status(:redirect)
        expect(flash[:alert]).to eq("Export failed. Submit a new export to try again.")
      end

      report = AccountReport.sole
      expect(AccountReportJob).to have_received(:perform_later).with(report.id).once
      expect(report.state).to eq("failed")
      # If the queue accepted the request but failed to acknowledge it, a
      # late worker must not generate the failed export.
      AccountReportJob.perform_now(report.id)
      expect(report.reload).to have_attributes(state: "failed", result: nil)

      allow(AccountReportJob).to receive(:perform_later).and_call_original
      new_key = SecureRandom.uuid
      perform_enqueued_jobs do
        post admin_report_workbench_generate_path, params: args.merge(request_key: new_key)
      end
      expect(AccountReport.find_by!(request_key: new_key).state).to eq("ready")
      expect(AccountReport.count).to eq(2)
    end
  end

  it "deduplicates an overlapping request and preserves a completed job after a lost acknowledgment" do
    owner = create(:admin_user)
    sign_in owner
    args = { fields: %w[name], request_key: SecureRandom.uuid }

    allow(AccountReportJob).to receive(:perform_later) do |id|
      # Exercise an overlapping submission after the first insert has committed,
      # while the original enqueue call is still in flight.
      duplicate = AccountReport.new(**args, admin_user: owner, ordering: "name", expires_at: 15.minutes.from_now)
      expect(duplicate.queue!.id).to eq(id)
      AccountReportJob.perform_now(id)
      raise ActiveJob::EnqueueError, "acknowledgment lost"
    end

    post admin_report_workbench_generate_path, params: args
    expect(response).to have_http_status(:redirect)
    report = AccountReport.sole
    expect(report.state).to eq("ready")
    expect(AccountReportJob).to have_received(:perform_later).with(report.id).once
  end

  it "caps outstanding jobs and rejects arbitrary sorts" do
    sign_in create(:admin_user)
    get admin_report_workbench_path, params: { ordering: "id" }
    expect(response).to have_http_status(:unprocessable_content)
    11.times { post admin_report_workbench_generate_path }
    expect(response).to have_http_status(:too_many_requests)
    expect(AccountReport.count).to eq(10)
  end
end
