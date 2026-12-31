# app/admin/contact_archives.rb
# frozen_string_literal: true

ActiveAdmin.register_page "Contact Archives" do
  menu parent: "Data & Workflows", priority: 8
  controller do
    before_action :load_selection, only: [ :index, :selected, :import ]

    private

    def load_selection
      return if action_name == "index" && !params.key?(:profile)
      return head :forbidden unless session[:archive_owner] == current_admin_user.id

      @people = ContactArchives::Review.new.selection(name_source: params[:profile], job_source: params[:position],
                                                       jordan: params[:jordan] == "1")
    rescue KeyError
      head :unprocessable_content
    end
  end

  page_action :verify, method: :post do
    session.delete(:archive_owner)
    if ContactArchives::Review.verified?(params[:records])
      session[:archive_owner] = current_admin_user.id
      redirect_to admin_contact_archives_path
    else
      head :unprocessable_content
    end
  end

  page_action :selected, method: :get do
    export = ContactArchives::SyntheticInspector.new.export(params[:kind], @people)
    response.headers["Cache-Control"] = "private, no-store"
    response.headers["X-Content-Type-Options"] = "nosniff"
    send_data export.fetch(:body), type: export.fetch(:content_type), filename: export.fetch(:filename)
  rescue KeyError
    head :not_found
  end

  page_action :import, method: :post do
    ContactArchives::Review.new.import!(@people, Account.find(params.require(:account).to_s))
    redirect_to admin_contact_archives_path, notice: "Selection imported."
  rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique
    head :conflict
  end


  content title: "ABBU Contact Archive Inspector" do
    inspector = ContactArchives::SyntheticInspector.new
    panel "Synthetic laboratory" do
      para "Three fictional contacts from a committed legacy plist ABBU bundle. No live Apple Contacts access or archive writer is enabled."
      para "Inspection and downloads never create or modify CRM records. Shared email/phone values are evidence, not proof that two people are the same."
      para "Parser: #{inspector.archive.sqlite? ? 'SQLite' : 'Legacy plist'} · Contacts: #{inspector.contacts.size} · Diagnostics: #{inspector.archive.diagnostics.size}"
      para "abbu #{Abbu::VERSION} · Exact source #{ContactArchives::SyntheticInspector::REVISION}"
      ul do
        ContactArchives::SyntheticInspector::EXPORTERS.each_key do |format|
          li link_to("Download synthetic #{format == 'vcf' ? 'vCard' : format.upcase}", admin_contact_archive_export_path(format_name: format))
        end
      end
    end
    panel "Reconcile synthetic records" do
      render partial: "admin/contact_archives/review", locals: { people: assigns[:people] }
    end
    inspector.contacts.each do |contact|
      panel contact.full_name do
        attributes_table_for contact do
          row(:nickname)
          row(:company)
          row(:job_title)
          row(:department)
          row("Contact image") { contact.image_path ? "Available" : "Not present in this fixture" }
        end
        %i[emails phones addresses urls related_names social_profiles notes].each do |field|
          h3 field.to_s.humanize
          pre JSON.pretty_generate(contact.public_send(field)), style: "white-space: pre-wrap; overflow-wrap: anywhere;"
        end
      end
    end
    panel "Exact shared-value evidence" do
      inspector.evidence.each do |candidate|
        h3 "#{candidate.fetch(:left)} / #{candidate.fetch(:right)}"
        pre JSON.pretty_generate(candidate.fetch(:signals)), style: "white-space: pre-wrap; overflow-wrap: anywhere;"
      end
      para "No automatic merge, probability claim or canonical identity is produced. Review choices above."
    end
    panel "Developer Notes" do
      para "ABBU plist fields → abbu normalized Ruby contacts → Rails review. The same normalized contacts feed the upstream CSV, JSON and vCard exporters."
      para "First / Last → first_name / last_name; Email.values → emails; Phone.values → phones; Address.values → addresses; Organization → company; Note → notes."
      para "No JavaScript is required. CRM-to-ABBU round-trip acceptance remain outstanding under #152."
    end
  end
end
