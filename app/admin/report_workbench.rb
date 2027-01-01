# app/admin/report_workbench.rb
# frozen_string_literal: true

ActiveAdmin.register_page "Report Workbench" do
  menu parent: "Data & Workflows"

  controller do
    before_action :prepare_report, only: [ :index, :generate ]

    private

    def prepare_report
      @report = AccountReport.new(admin_user: current_admin_user, expires_at: 15.minutes.from_now,
                                  request_key: params.fetch(:request_key, SecureRandom.uuid),
                                  fields: params.fetch(:fields, params.key?(:commit) ? [] : AccountReport::COLUMNS),
                                  ordering: params.fetch(:ordering, "name"), region: params[:region].to_s)
      head :unprocessable_content unless @report.valid?
    end
  end

  page_action :generate, method: :post do
    report = @report.queue!
    if report.state == "failed"
      redirect_to admin_report_workbench_path(fields: report.fields, ordering: report.ordering, region: report.region),
                  alert: "Export failed. Submit a new export to try again."
    else
      redirect_to admin_report_workbench_path
    end
  rescue ActiveRecord::RecordNotSaved
    head :too_many_requests
  end

  page_action :download, method: :get do
    report = AccountReport.find_signed(params[:token].to_s, purpose: :report_download)
    unless report && report.admin_user_id == current_admin_user.id && report.state == "ready" && report.expires_at.future?
      next head :not_found
    end

    response.headers["Cache-Control"] = "private, no-store"
    response.headers["X-Content-Type-Options"] = "nosniff"
    send_data report.result, filename: "accounts.csv", type: "text/csv", disposition: "attachment"
  end

  content title: "Report Workbench" do
    report = assigns.fetch(:report)
    jobs = AccountReport.where(admin_user: current_admin_user, expires_at: Time.current..).order(id: :desc)
    panel "Account directory" do
      para "Preview five rows. Each job reads up to 500 current accounts. Ten exports per administrator per 15 minutes."
      react_component "ReportFields", props: { columns: AccountReport::COLUMNS, selected: report.fields,
                                               pending: jobs.where(state: %w[queued running]).count },
                      fallback: -> { tag.p("Choose fields below and refresh to check progress.") }
      render partial: "admin/report_workbench/report", locals: { report: report }
    end
    panel "Your exports" do
      para link_to("Refresh progress", admin_report_workbench_path)
      jobs.each do |job|
        para "##{job.id} · #{job.fields.join(', ')} · #{job.state} · expires #{job.expires_at}"
        if job.state == "ready"
          token = job.signed_id(purpose: :report_download, expires_in: 15.minutes)
          para link_to("Download CSV ##{job.id}", admin_report_workbench_download_path(token: token), data: { turbo: false })
        end
      end
    end
  end
end
