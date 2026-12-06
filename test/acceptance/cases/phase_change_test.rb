# frozen_string_literal: true

require "acceptance/test_helper"

class PhaseChangeTest < AcceptanceTest
  # Scenario 3: Changing the current phase in the data updates everything.
  def test_changing_current_phase_updates_home_and_strip
    site_built_from :phase_2_current
    visit :home

    see_now_strip(
      phase: 2,
      of: 6,
      title: "Networking",
      expected: "July 2027"
    )
    see_current_phase_on_home(
      phase: 2,
      of: 6,
      title: "Networking"
    )
    see_home_next_phase(
      phase: 3,
      title: "Scripting, automation and infrastructure as code"
    )
    see_route_states(
      1 => "Done",
      2 => "Now",
      3 => "Next",
      4 => "Later",
      5 => "Later",
      6 => "Later"
    )
    see_phase_one_is_no_longer_current
  end

  def test_changing_current_phase_updates_the_path_and_its_strip
    site_built_from :phase_2_current
    visit :path

    see_now_strip(
      phase: 2,
      of: 6,
      title: "Networking",
      expected: "July 2027"
    )
    see_path_states(
      1 => "Done",
      2 => "Now",
      3 => "Next",
      4 => "Later",
      5 => "Later",
      6 => "Later"
    )
    see_phase_one_is_no_longer_current
  end
end
