# app/admin/live_jobs.rb
# frozen_string_literal: true

ActiveAdmin.register_page "Live Jobs" do
  menu label: "Live Jobs", parent: "Operations", priority: 1

  controller do
    before_action :load_receipt

    private

    def load_receipt
      return if params[:operation_id].blank?

      @receipt = current_admin_user.operations.find_by!(public_id: params[:operation_id].to_s)
    end
  end

  content title: "Live Jobs / Operations Center" do
    operations = current_admin_user.operations.recent_first.limit(20)

    if assigns[:receipt]
      selected = assigns.fetch(:receipt)
      operations = [ selected ] + operations.where.not(id: selected.id).limit(19).to_a
      panel "Command receipt" do
        para selected.public_id
        para "Snapshot · #{selected.state} · #{selected.progress}%"
        if selected.retry_of_id
          parent = current_admin_user.operations.find(selected.retry_of_id)
          para link_to("Previous receipt", admin_live_jobs_path(operation_id: parent.public_id))
        end
        ol do
          selected.events.each { |event| li "#{event.sequence} · #{event.state} · #{event.progress}% · #{event.message}" }
        end
        para selected.result if selected.result.present?
        para selected.error if selected.error.present?
        para link_to("Refresh receipt", admin_live_jobs_path(operation_id: selected.public_id))
        action = selected.retryable? ? "retry" : "cancel"
        para link_to("Review #{action}", admin_command_palette_path(command: "#{action}:#{selected.id}"))
      end
    end

    panel "Persistent work, live transport" do
      para "Solid Queue performs bounded work and SQLite preserves every lifecycle event. Solid Cable only transports state."
      para do
        text_node "This application consumes the "
        a "activeadmin-react operation protocol", href: "https://github.com/scarver2/activeadmin-react#asynchronous-action-cable-operations"
        text_node "."
      end
    end

    react_component(
      "OperationsCenter",
      props: {
        createUrl: Rails.application.routes.url_helpers.admin_operations_path,
        operations: operations.map { |operation| Operations::Serializer.new(operation).as_json },
        telemetry: Showcase::Telemetry::Snapshot.new.as_json
      },
      fallback: lambda {
        safe_join([
          tag.p("Live updates need JavaScript, but operation state and controls remain server-owned."),
          form_with(url: Rails.application.routes.url_helpers.admin_operations_path, method: :post) do |form|
            safe_join([
              form.hidden_field(:kind, value: "successful_demo"),
              form.hidden_field(:idempotency_key, value: SecureRandom.uuid),
              form.submit("Start bounded demo operation")
            ])
          end,
          tag.ul do
            safe_join(operations.map do |operation|
              tag.li("#{operation.public_id}: #{operation.state} — #{operation.progress}% — #{operation.message}")
            end)
          end
        ])
      },
      class: "mt-6"
    )
  end
end
