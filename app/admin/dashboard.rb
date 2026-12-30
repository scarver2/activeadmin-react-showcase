# app/admin/dashboard.rb
# frozen_string_literal: true

ActiveAdmin.register_page "Dashboard" do
  menu label: proc { safe_join([ showcase_icon(:dashboard, landmark: true), "Showcase Home" ]) },
       parent: "Overview", priority: 1

  content title: "Showcase Home" do
    metrics = DailyMetric.where(recorded_on: Date.current)

    react_component(
      "MasterDashboard",
      props: {
        groups: Showcase::WorkspaceCatalog.groups,
        metrics: [
          { label: "Portfolio", value: number_with_delimiter(Account.count), detail: "accounts in view", icon: "customers" },
          { label: "Active today", value: number_with_delimiter(metrics.sum(:active_users)), detail: "people engaged", icon: "people" },
          {
            label: "Revenue pulse",
            value: number_to_currency(metrics.sum(:revenue_cents) / 100.0, precision: 0),
            detail: "synthetic month to date",
            icon: "reports"
          }
        ]
      },
      fallback: lambda {
        safe_join([
          tag.p("All dashboard workspaces remain available without JavaScript."),
          *Showcase::WorkspaceCatalog.groups.map do |group|
            tag.section do
              safe_join([ tag.h2(group.fetch(:label)), tag.p(group.fetch(:state)), tag.ul do
                safe_join(group.fetch(:tools).map { |tool| tag.li(link_to(tool.fetch(:label), tool.fetch(:url))) })
              end ])
            end
          end
        ])
      },
      class: "master-dashboard-mount"
    )
  end
end
