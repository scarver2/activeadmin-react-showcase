# app/admin/integration_lab.rb
# frozen_string_literal: true

ActiveAdmin.register_page "Integration Lab" do
  menu parent: "Developer Tools"

  controller do
    before_action :load_receipt, only: [ :index, :recover ]

    private

    def show_receipt
      redirect_to admin_integration_lab_path(receipt: @receipt.id)
    end


    def load_receipt
      return if action_name == "index" && !params.key?(:receipt)

      @receipt = IntegrationReceipt.where(admin_user: current_admin_user).find(params.require(:receipt).to_s)
    end
  end

  page_action :simulate, method: :post do
    @receipt = IntegrationReceipt.start!(owner: current_admin_user, scenario: params.require(:scenario).to_s,
                                        key: params.require(:request_key).to_s)
    show_receipt
  rescue ActiveRecord::RecordInvalid
    head :unprocessable_content
  end

  page_action :recover, method: :post do
    @receipt.recover!(step: params[:step], expected_attempt: params[:attempt])
    show_receipt
  end

  content title: "Integration Lab" do
    para "Synthetic provider · no external requests or credentials. The clock only advances when you choose."
    panel "Simulate a delivery" do
      text_node form_with(url: admin_integration_lab_simulate_path, method: :post) { |form|
        safe_join([ form.hidden_field(:request_key, value: SecureRandom.uuid),
                    form.label(:scenario, "Provider response"),
                    form.select(:scenario, IntegrationReceipt::SCENARIOS.map { |key| [ key.humanize, key ] }),
                    form.submit("Run simulation", class: "rounded border px-4 py-2") ], " ")
      }
    end
    if assigns[:receipt]
      receipt = assigns.fetch(:receipt)
      panel "Delivery receipt ##{receipt.id}" do
        para "#{receipt.scenario.humanize} · #{receipt.state} · T+#{receipt.tick}s", role: "status"
        ol do
          receipt.events.each { |event| li event }
        end
        if receipt.state == "waiting"
          waiting = receipt.retry_at > receipt.tick
          text_node button_to(waiting ? "Advance clock to #{receipt.retry_at}s" : "Retry delivery",
                              admin_integration_lab_recover_path, class: "rounded border px-4 py-2",
                              params: { receipt: receipt.id, attempt: receipt.attempt, step: waiting ? "advance" : "retry" })
        end
      end
    end
    panel "Your recent deliveries" do
      ul do
        IntegrationReceipt.where(admin_user: current_admin_user).order(id: :desc).limit(10).each do |item|
          li link_to("##{item.id} · #{item.scenario.humanize} · #{item.state}", admin_integration_lab_path(receipt: item.id))
        end
      end
    end
  end
end
