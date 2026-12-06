# frozen_string_literal: true

require "acceptance/test_helper"

class NoLabGearTest < AcceptanceTest
  # Scenario 15: No lab gear terms anywhere in the built site.
  def test_no_lab_gear_terms_appear_anywhere_in_built_site
    site_built_from :real_data

    see_no_lab_gear_anywhere_in_built_site([
      "OPNsense",
      "Proxmox",
      "Cisco",
      "2960",
      "Pi-hole",
      "TP-Link",
      "Ubiquiti",
      "Catalyst"
    ])
  end
end
