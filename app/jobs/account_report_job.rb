# app/jobs/account_report_job.rb
# frozen_string_literal: true

class AccountReportJob < ApplicationJob
  def perform(id)
    AccountReport.find_by(id:)&.generate!
  end
end
