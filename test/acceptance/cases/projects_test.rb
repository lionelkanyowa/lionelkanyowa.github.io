# frozen_string_literal: true

require "acceptance/test_helper"

class ProjectsTest < AcceptanceTest
  # Scenario 13: Projects is honest while empty.
  def test_projects_shows_honest_empty_note_without_hardware_or_tool_lists
    site_built_from :real_data
    visit :projects

    see_headline "What I'm building"
    see_projects_empty_state(
      label: "Write-ups · 0 published",
      note: "Nothing published yet. The first write-ups will come from the Phase 1 work, once it's done and cleaned for a public repo.",
      forbidden_terms: [
        "OPNsense",
        "Proxmox",
        "Current areas",
        "Home lab",
        "Launch School"
      ]
    )
  end
end
