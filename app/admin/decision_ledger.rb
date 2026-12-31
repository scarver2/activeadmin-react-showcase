# app/admin/decision_ledger.rb
# frozen_string_literal: true

ActiveAdmin.register_page "Decision Ledger" do
  menu parent: "Developer Tools"

  controller do
    before_action do
      @ledger = ArchitectureDecision.where(admin_user: current_admin_user)
    end

    before_action(only: :accept) { @proposal = @ledger.find(params.require(:decision).to_s) }
    before_action only: :propose do
      @references = { predecessor: reference(:predecessor), dependency: reference(:dependency) }
    end

    private

    def reference(field)
      @ledger.where(state: "accepted").find(params[field].to_s) if params[field].present?
    end
  end

  page_action :propose, method: :post do
    @ledger.create!(params.permit(*ArchitectureDecision::FIELDS).merge(@references))
    redirect_to admin_decision_ledger_path
  rescue ActiveRecord::RecordInvalid
    redirect_to admin_decision_ledger_path, alert: "Complete every field within the stated limits."
  end

  page_action :accept, method: :post do
    @proposal.accept!
    redirect_to admin_decision_ledger_path
  rescue ActiveRecord::RecordNotSaved
    redirect_to admin_decision_ledger_path, alert: "Conflict. Review current decisions and propose again."
  end

  content title: "Decision Ledger" do
    para "Your architecture record · Only explicit acceptance changes policy. Treat AI suggestions as unverified drafts."
    ledger = assigns.fetch(:ledger)
    panel "Why is the system this way?" do
      react_component "DecisionIndex", props: { rows: ledger.order(id: :desc).pluck(:id, :title, :state, :implementation) },
                      fallback: -> { tag.p("Browse the complete record below.") }
    end
    render partial: "admin/decision_ledger/ledger", locals: { ledger: ledger }
  end
end
