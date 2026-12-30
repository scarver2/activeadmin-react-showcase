# app/admin/c64_geos_laboratory.rb
# frozen_string_literal: true

ActiveAdmin.register_page "C64 GEOS Laboratory" do
  menu parent: "Overview", label: "C64 GEOS Laboratory", priority: 41,
       url: proc { admin_c64_geos_laboratory_path }

  content title: "C64 GEOS — Heritage Laboratory" do
    workspace = Showcase::HeritageAccountsWorkspace.new(status: params[:status])

    render partial: "admin/c64_geos_laboratory/workspace",
           locals: { accounts: workspace.accounts, status: workspace.status }
  end
end
