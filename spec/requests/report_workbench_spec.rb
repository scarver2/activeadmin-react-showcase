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

  it "caps outstanding jobs and rejects arbitrary sorts" do
    sign_in create(:admin_user)
    get admin_report_workbench_path, params: { ordering: "id" }
    expect(response).to have_http_status(:unprocessable_content)
    11.times { post admin_report_workbench_generate_path }
    expect(response).to have_http_status(:too_many_requests)
    expect(AccountReport.count).to eq(10)
  end
end
