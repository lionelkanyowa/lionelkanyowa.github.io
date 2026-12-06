# frozen_string_literal: true

require "acceptance/test_helper"

class ExpectedDatesTest < AcceptanceTest
  # Scenario 4: Only expected finish dates show.
  def test_path_shows_only_expected_finish_dates_for_phases_one_to_three_and_none_for_four_to_six
    site_built_from :real_data
    visit :path

    see_phase_dates(
      1 => "Expected March 2027",
      2 => "Expected July 2027",
      3 => "Expected December 2027",
      4 => nil,
      5 => nil,
      6 => nil
    )
    see_no_start_dates_or_ranges
  end

  def test_home_shows_only_the_expected_finish_date_and_no_start_dates_or_ranges
    site_built_from :real_data
    visit :home

    see_home_expected_date "Expected March 2027"
    see_no_start_dates_or_ranges
  end
end
