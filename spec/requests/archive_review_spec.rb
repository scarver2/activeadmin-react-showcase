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
end
