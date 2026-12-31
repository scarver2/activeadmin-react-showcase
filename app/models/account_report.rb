# app/models/account_report.rb
# frozen_string_literal: true

require "csv"

class AccountReport < ApplicationRecord
  COLUMNS = %w[name plan region status].freeze
  belongs_to :admin_user
  validates :request_key, format: { with: /\A[0-9a-f-]{36}\z/ }
  validates :region, inclusion: { in: Account::REGIONS }, allow_blank: true
  validates :ordering, inclusion: { in: COLUMNS }
  validates :fields, presence: true
  validate do
    errors.add(:fields, :invalid) unless fields.is_a?(Array) && (fields & COLUMNS) == fields
  end

  def rows(limit = 500)
    validate!
    scope = Account.order(ordering.to_sym, :id)
    scope = scope.where(region:) if region.present?
    scope.limit(limit).pluck(*fields.map(&:to_sym)).map { |row| Array(row) }
  end

  def queue!
    admin_user.with_lock do
      reports = self.class.where(admin_user:)
      return if reports.exists?(request_key:)

      raise ActiveRecord::RecordNotSaved if reports.where(expires_at: Time.current..).count >= 10

      save!
    end
    AccountReportJob.perform_later(id)
  end

  def generate!
    with_lock do
      return unless state == "queued" && expires_at.future?

      update!(state: "running")
    end
    output = CSV.generate(force_quotes: true) do |csv|
      csv << fields
      rows.each do |row|
        csv << row.map { |value| spreadsheet_cell(value) }
      end
    end
    update!(result: output, state: "ready")
  rescue StandardError
    update!(state: "failed")
    raise
  end

  private

  def spreadsheet_cell(value)
    text = value.to_s.gsub(/[[:cntrl:]]/, " ")
    text.lstrip.start_with?("=", "+", "-", "@") ? "'#{text}" : text
  end
end
