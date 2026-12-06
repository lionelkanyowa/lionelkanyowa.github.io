# frozen_string_literal: true

require "acceptance/test_helper"

class DoorwaysTest < AcceptanceTest
  # Scenario 17: Doorway lines make sense to a stranger.
  def test_doorway_lines_describe_each_page_plainly_and_track_current_phase
    site_built_from :real_data
    visit :home

    see_doorway_lines(
      "Journey" => "The six-phase path I'm on. Phase 1 in progress.",
      "Journal" => "Notes from the work, newest first.",
      "Videos" => "Walkthroughs and updates on YouTube.",
      "Projects" => "Nothing published yet. Coming as I build."
    )
    see_no_bare_doorway_counts

    site_built_from :phase_2_current
    visit :home

    see_doorway_lines(
      "Journey" => "The six-phase path I'm on. Phase 2 in progress."
    )
  end
end
