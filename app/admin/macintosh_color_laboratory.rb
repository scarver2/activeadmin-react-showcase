# app/admin/macintosh_color_laboratory.rb
# frozen_string_literal: true

ActiveAdmin.register_page "Macintosh Color Laboratory" do
  menu parent: "Overview", label: "Macintosh Color Laboratory", priority: 40,
       url: proc { admin_macintosh_color_laboratory_path }

  content title: "Macintosh Color — Heritage Laboratory" do
    workspace = Showcase::HeritageAccountsWorkspace.new(status: params[:status])

    render partial: "admin/macintosh_color_laboratory/workspace",
           locals: { accounts: workspace.accounts, status: workspace.status }
  end
end
