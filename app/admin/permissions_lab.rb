# app/admin/permissions_lab.rb
# frozen_string_literal: true

ActiveAdmin.register_page "Permissions Lab" do
  menu parent: "Developer Tools", label: "Permissions Lab"

  controller do
    helper_method :persona

    def persona
      lab = session[:permissions_lab]
      return "observer" unless lab && lab["owner"] == current_admin_user.id

      lab["role"]
    end
  end

  page_action :switch, method: :post do
    role = params[:role]
    return head :bad_request unless %w[observer editor].include?(role)

    session[:permissions_lab] = { "owner" => current_admin_user.id, "role" => role }
    flash[:notice] = role == "editor" ? "Acting as editor in this lab." : "Acting as observer in this lab."
    redirect_to admin_permissions_lab_path
  end

  page_action :sample, method: :post do
    return head :forbidden unless persona == "editor"

    current_admin_user.saved_views.find_or_create_by!(name: "Permissions lab sample") do |view|
      view.definition = SavedView::DEFAULT_DEFINITION.deep_dup
    end
    redirect_to admin_permissions_lab_path
  end

  page_action :favorite, method: :post do
    return head :forbidden unless persona == "editor"

    view = current_admin_user.saved_views.find(params.require(:view_id))
    view.update!(favorite: true)
    redirect_to admin_permissions_lab_path, notice: "Added to favorites."
  rescue ActiveRecord::RecordInvalid
    redirect_to admin_permissions_lab_path, alert: "Repair this workspace before changing favorites."
  end

  content title: "Permissions Lab" do
    render partial: "admin/permissions_lab/lab", locals: { role: persona, views: current_admin_user.saved_views.order(id: :desc).limit(20) }
  end
end
