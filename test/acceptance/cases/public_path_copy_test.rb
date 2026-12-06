# frozen_string_literal: true

require "acceptance/test_helper"

class PublicPathCopyTest < AcceptanceTest
  # Scenario 20: The path speaks in public terms.
  def test_phase_two_describes_home_lab_and_ccna_study_without_a_goal_label
    site_built_from :real_data
    visit :path

    see_phase_summary_without_goals(
      2,
      "Learning network fundamentals by designing and building my own home lab, while studying for the CCNA."
    )
  end

  def test_path_contains_no_internal_decision_or_hedge_language
    site_built_from :real_data
    visit :path

    see_no_internal_roadmap_hedges([
      "later decision",
      "not a promise",
      "chosen by",
      "at a review",
      "start applying",
      "AZ-305",
      "SC-500"
    ])
  end
end
