# frozen_string_literal: true

require "acceptance/test_helper"

class PublicCopyFramingTest < AcceptanceTest
  # Scenario 21: Public copy says what he is working on and the goal, with no disclaimers.
  def test_home_phase_one_note_states_current_study_and_goal_with_date_from_data
    site_built_from :real_data
    visit :home

    see_home_phase_note(
      "I'm studying Linux fundamentals with KodeKloud. The goal is to sit the LFCS.",
      expected_date: "March 2027"
    )
  end

  def test_no_built_page_contains_disclaimer_or_defensive_wording_in_text_or_labels
    site_built_from :real_data

    see_no_disclaimer_wording_on_any_page([
      "not certificates",
      "certificates I hold",
      "in-progress goals",
      "not yet earned",
      "not earned",
      "I don't yet hold",
      "not a promise",
      "later decision"
    ])
  end
end
