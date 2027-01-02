# spec/requests/archive_review_spec.rb
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Archive review" do
  let(:files) do
    ContactArchives::Review::FILES.map do |name|
      Rack::Test::UploadedFile.new(ContactArchives::Review::ROOT.join(name).to_s, "application/octet-stream")
    end
  end

  it "requires exact synthetic inputs, exports a reviewed selection and rolls back conflicts" do
    sign_in create(:admin_user)
    target = create(:account)
    choice = { profile: "Morgan", position: "Operations Lead", jordan: "1", account: target.id }
    post admin_contact_archives_import_path, params: choice
    expect(response).to have_http_status(:forbidden)
    post admin_contact_archives_verify_path, params: { records: files.take(2) }
    expect(response).to have_http_status(:unprocessable_content)
    expect { post admin_contact_archives_verify_path, params: { records: files } }.not_to change(Contact, :count)
    get admin_contact_archives_path, params: choice
    expect(response.body).to include("Canonical preview")
    get admin_contact_archives_selected_path, params: choice.merge(kind: "json")
    expect(JSON.parse(response.body).size).to eq(2)
    expect(response.body).to include("Operations Lead")
    conflict = create(:contact, email: "jordan@example.test")
    expect { post admin_contact_archives_import_path, params: choice }.not_to change(Contact, :count)
    expect(response).to have_http_status(:conflict)
    conflict.destroy!
    expect { 2.times { post admin_contact_archives_import_path, params: choice } }.to change(Contact, :count).by(2)
    expect(Contact.find_by!(email: "avery@example.test").job_title).to eq("Operations Lead")
  end

  it "compares persisted contacts and exports only the imported CRM subset" do
    sign_in create(:admin_user)
    target = create(:account)
    choice = { profile: "Morgan", position: "Operations Lead", jordan: "1", account: target.id }
    post admin_contact_archives_verify_path, params: { records: files }
    get admin_contact_archives_crm_path(kind: "json")
    expect(response).to have_http_status(:forbidden)
    post admin_contact_archives_import_path, params: choice
    follow_redirect!
    expect(response.body).to include("What the CRM retained", "Additional emails", "Unspecified (CRM default)")
    other = create(:contact, account: target)
    %w[json csv vcf].each do |kind|
      get admin_contact_archives_crm_path(kind: kind), params: { ids: [ other.id ] }
      expect(response).to have_http_status(:ok)
      expect(response.headers["Content-Disposition"]).to include("northstar-crm.#{kind}")
      expect(response.headers["Cache-Control"]).to include("no-store")
      expect(response.headers["X-Content-Type-Options"]).to eq("nosniff")
      expect(response.body).to include("avery@example.test", "jordan@example.test")
      if kind == "csv"
        expect(response.body).not_to include("Unspecified")
      else
        expect(response.body).to include("Operations Lead", "Unspecified")
      end
      expect(response.body).not_to include(other.email)
      expect(response.body).not_to include("avery.home@example.test")
      expect(response.body).not_to include("Bluebonnet")
    end
    get admin_contact_archives_crm_path(kind: "json")
    exported = JSON.parse(response.body).map do |row|
      [ row.fetch("first_name"), row.fetch("last_name"), row.fetch("job_title"), row.fetch("emails").fetch(0).fetch("address") ]
    end
    expect(exported).to eq(Contact.where(email: %w[avery@example.test jordan@example.test])
                                  .order(:id).pluck(:first_name, :last_name, :job_title, :email))
    get admin_contact_archives_crm_path(kind: "abbu")
    expect(response).to have_http_status(:not_found)
    Contact.find_by!(email: "jordan@example.test").update!(job_title: "Edited")
    get admin_contact_archives_crm_path(kind: "json")
    expect(response).to have_http_status(:conflict)
    get admin_contact_archives_crm_path(kind: "json")
    expect(response).to have_http_status(:forbidden)
  end

  it "restricts the receipt to the latest import and verified administrator" do
    get admin_contact_archives_crm_path(kind: "json")
    expect(response).to redirect_to(new_admin_user_session_path)
    sign_in create(:admin_user)
    post admin_contact_archives_verify_path, params: { records: files }
    choice = { profile: "Morgan", position: "Operations Lead", account: create(:account).id }
    post admin_contact_archives_import_path, params: choice
    post admin_contact_archives_import_path, params: { jordan: "1", account: choice[:account] }
    get admin_contact_archives_crm_path(kind: "json")
    expect(JSON.parse(response.body).pluck("first_name")).to eq([ "Jordan" ])
    sign_in create(:admin_user)
    get admin_contact_archives_crm_path(kind: "json")
    expect(response).to have_http_status(:forbidden)
  end

  %w[tampered oversized renamed duplicate].each do |variant|
    it "rejects a #{variant} file and revokes the earlier verification" do
      sign_in create(:admin_user)
      post admin_contact_archives_verify_path, params: { records: files }
      expect(response).to redirect_to(admin_contact_archives_path)
      name = variant == "renamed" ? "other.abcdp" : "avery.abcdp"
      payload = ContactArchives::Review::ROOT.join("avery.abcdp").binread
      payload = payload.reverse if variant == "tampered"
      payload = "x" * 4097 if variant == "oversized"
      replacement = Rack::Test::UploadedFile.new(StringIO.new(payload), "application/octet-stream", original_filename: name)
      records = files.dup
      records[variant == "duplicate" ? 1 : 0] = replacement
      expect { post admin_contact_archives_verify_path, params: { records: } }.not_to change(Contact, :count)
      expect(response).to have_http_status(:unprocessable_content)
      post admin_contact_archives_import_path, params: { jordan: "1", account: create(:account).id }
      expect(response).to have_http_status(:forbidden)
    end
  end
end
