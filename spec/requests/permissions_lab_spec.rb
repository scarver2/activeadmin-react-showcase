# spec/requests/permissions_lab_spec.rb
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Permissions lab" do
  let(:owner) { create(:admin_user) }
  let(:view) { owner.saved_views.create!(name: "My view", definition: SavedView::DEFAULT_DEFINITION.merge("query" => "EditorOnly")) }

  it "checks the acting role and owner on every request" do
    get admin_permissions_lab_path
    expect(response).to redirect_to(new_admin_user_session_path)
    sign_in owner
    view
    get admin_permissions_lab_path
    expect(response.body).to include("My view")
    expect(response.body).not_to include("EditorOnly")
    post admin_permissions_lab_sample_path
    expect(response).to have_http_status(:forbidden)
    post admin_permissions_lab_switch_path, params: { role: "superuser" }
    expect(response).to have_http_status(:bad_request)
    post admin_permissions_lab_switch_path, params: { role: "editor" }
    follow_redirect!
    expect(response.body).to include("EditorOnly")
    other = create(:admin_user).saved_views.create!(name: "Elsewhere", definition: SavedView::DEFAULT_DEFINITION)
    post admin_permissions_lab_favorite_path, params: { view_id: other.id }
    expect(response).to have_http_status(:not_found)
    post admin_permissions_lab_switch_path, params: { role: "observer" }
    post admin_permissions_lab_favorite_path, params: { view_id: view.id, role: "editor" }
    expect(response).to have_http_status(:forbidden)
    expect(view.reload).not_to be_favorite
    post admin_permissions_lab_switch_path, params: { role: "editor" }
    expect { 2.times { post admin_permissions_lab_sample_path } }.to change(SavedView, :count).by(1)
    post admin_permissions_lab_favorite_path, params: { view_id: view.id }
    expect(view.reload).to be_favorite
  end
end
