# app/admin/accessibility_lab.rb
# frozen_string_literal: true

ActiveAdmin.register_page "Accessibility Lab" do
  menu parent: "Developer Tools"

  content title: "Accessibility Lab" do
    para "Inspect this page with the keyboard. These observations support manual review and cannot certify WCAG conformance."
    panel "Inspection mode" do
      react_component "FocusInspector", props: {}, fallback: lambda {
        tag.p("Use Tab and Shift+Tab to check the visible focus ring. JavaScript enables the live focus readout.")
      }
    end
    panel "Search and recovery" do
      para "Press Control+K or Command+K. Check that the search dialog opens with focus on the combobox. Search for Calendar, listen for status updates and press Escape to return to Search Showcase."
      para link_to("Use the server search without JavaScript", admin_command_palette_path)
    end
    panel "Field errors and disclosure" do
      render partial: "admin/accessibility_lab/inspection"
    end
    panel "Contrast and motion" do
      para "Try both palettes and inspect the field outline at 200% zoom. With forced colors, check system outlines. With reduced motion, verify that focus changes remain immediate. Use a touch device to check target spacing."
      para link_to("Inspect contrast pairs in Theme Studio", admin_theme_studio_path)
    end
  end
end
