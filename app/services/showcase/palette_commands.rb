# app/services/showcase/palette_commands.rb
# frozen_string_literal: true

module Showcase
  # Adapts existing domain commands; it does not own their mutation semantics.
  class PaletteCommands
    def initialize(admin_user:)
      raise GlobalSearch::Unauthorized unless admin_user&.persisted?

      @admin_user = admin_user
    end

    def search(query)
      candidates = admin_user.operations.where(state: %w[queued running]).order(id: :desc).limit(5).map do |operation|
        descriptor("cancel", operation)
      end
      candidates += admin_user.notifications.where(dismissed_at: nil).order(id: :desc).limit(5).map do |notification|
        descriptor("dismiss", notification)
      end
      candidates << descriptor("run", nil) if query.present?
      candidates.concat(admin_user.operations.where(state: Operation::TERMINAL_STATES).recent_first.limit(5).map do |operation|
        descriptor("retry", operation)
      end)
      candidates.select { |item| item.fetch(:label).downcase.include?(query.downcase) }
    end

    def find(key)
      action, id = key.to_s.split(":", 2)
      record = case action
      when "run"
        raise ActiveRecord::RecordNotFound unless id == "summary"
        nil
      when "retry" then admin_user.operations.where(state: Operation::TERMINAL_STATES).find(id)
      when "cancel" then admin_user.operations.where(state: %w[queued running]).find(id)
      when "dismiss" then admin_user.notifications.where(dismissed_at: nil).find(id)
      else raise ActiveRecord::RecordNotFound
      end
      descriptor(action, record)
    end

    def execute(key, request_id: nil)
      item = find(key)
      action, id = key.split(":", 2)
      case action
      when "run", "retry"
        unless request_id.is_a?(String) && request_id.match?(/\A[0-9a-f-]{36}\z/)
          raise ActionController::BadRequest, "Missing command identity"
        end
        token = "palette:#{item.fetch(:id)}:#{request_id}"
        operation = if action == "retry"
          Operations::Retry.call(operation: admin_user.operations.find(id), admin_user:, request_idempotency_key: token)
        else
          Operations::Create.call(admin_user:, kind: "successful_demo", request_idempotency_key: token)
        end
        return Rails.application.routes.url_helpers.admin_live_jobs_path(operation_id: operation.public_id)
      when "cancel"
        Operations::Cancel.call(operation: admin_user.operations.find(id), idempotency_key: "palette-cancel:#{id}")
      when "dismiss"
        ActivityCenter::MutateState.call(notification: admin_user.notifications.find(id), mutation: "dismiss")
      end
      item.fetch(:destination)
    end

    private

    attr_reader :admin_user

    def descriptor(action, record)
      key = "#{action}:#{record&.id || 'summary'}"
      label = case action
      when "run" then "Run account summary demo"
      when "retry" then "Retry operation #{record.public_id}"
      when "cancel" then "Cancel operation #{record.public_id}"
      when "dismiss" then "Dismiss notification #{record.id}"
      end
      destination = action == "dismiss" ? "/admin/activity_center" : Rails.application.routes.url_helpers.admin_live_jobs_path(operation_id: record&.public_id)
      { id: key, kind: "Command", group: "Permitted commands", label:, description: "Requires confirmation; Rails rechecks ownership and availability.",
        url: Rails.application.routes.url_helpers.admin_command_palette_path(command: key), destination: }
    end
  end
end
