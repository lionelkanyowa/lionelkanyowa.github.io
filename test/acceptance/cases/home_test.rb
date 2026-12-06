# frozen_string_literal: true

require "acceptance/test_helper"

class HomeTest < AcceptanceTest
  # Scenario 1: Home shows who and where.
  def test_home_shows_who_lionel_is_and_where_he_is_on_the_path
    site_built_from :real_data
    visit :home

    see_identity(
      name: "Lionel Kanyowa",
      role: "network and systems administrator at a nonprofit in Michigan"
    )
    see_headline "I run systems for a living, and I'm studying to get better at it."
    see_current_phase_on_home(
      phase: 1,
      of: 6,
      title: "Linux, Docker and LFCS"
    )
  end

  def test_home_links_to_journey_journal_videos_and_projects
    site_built_from :real_data
    visit :home

    see_home_doorways(
      "Journey" => "/journey/",
      "Journal" => "/studylog/",
      "Videos" => "/videos/",
      "Projects" => "/projects/"
    )
  end
end
