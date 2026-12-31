# spec/requests/accessibility_lab_spec.rb
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Accessibility lab" do
  it "keeps descriptions and validation available without the inspector" do
    get admin_accessibility_lab_path
    expect(response).to redirect_to(new_admin_user_session_path)
    sign_in create(:admin_user)
    get admin_accessibility_lab_path(example: "")
    assert_select 'input[aria-invalid="true"][aria-describedby="name-error"]'
    assert_select '#name-error[role="alert"]'
    get admin_accessibility_lab_path(example: "Test")
    assert_select 'input[aria-invalid="false"][aria-describedby="name-hint"]'
    assert_select '[role="status"]', text: "Example accepted."
  end
end
