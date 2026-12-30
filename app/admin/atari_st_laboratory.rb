# app/admin/atari_st_laboratory.rb
# frozen_string_literal: true

ActiveAdmin.register_page "Atari ST Laboratory" do
  menu parent: "Overview", label: "Atari ST Laboratory", priority: 42,
       url: proc { admin_atari_st_laboratory_path }

  content title: "Atari ST — Heritage Laboratory" do
    workspace = Showcase::HeritageAccountsWorkspace.new(status: params[:status])

    render partial: "admin/atari_st_laboratory/workspace",
           locals: { accounts: workspace.accounts, status: workspace.status }
  end
end
