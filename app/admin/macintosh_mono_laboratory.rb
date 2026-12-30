# app/admin/macintosh_mono_laboratory.rb
# frozen_string_literal: true

ActiveAdmin.register_page "Macintosh Mono Laboratory" do
  menu parent: "Overview", label: "Macintosh Mono Laboratory", priority: 39,
       url: proc { admin_macintosh_mono_laboratory_path }

  content title: "Macintosh Mono — Heritage Laboratory" do
    workspace = Showcase::HeritageAccountsWorkspace.new(status: params[:status])

    render partial: "admin/macintosh_mono_laboratory/workspace",
           locals: { accounts: workspace.accounts, status: workspace.status }
  end
end
