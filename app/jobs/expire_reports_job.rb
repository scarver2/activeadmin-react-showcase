# app/jobs/expire_reports_job.rb
# frozen_string_literal: true

class ExpireReportsJob < ApplicationJob
  def perform
    AccountReport.where(expires_at: ..Time.current).in_batches.delete_all
  end
end
