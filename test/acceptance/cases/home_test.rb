# frozen_string_literal: true

require "acceptance/test_helper"

class HomeTest < AcceptanceTest
  # Scenario 1: Home shows who and where (revised per REVISION-1 and REVISION-4).
  def test_home_shows_who_lionel_is_and_where_he_is_on_the_path
    site_built_from :real_data
    visit :home

    see_identity name: "Lionel Kanyowa"
    see_headline "I run systems for a living, and I'm studying to get better at it."
    see_intro "I'm Lionel. I work on infrastructure: identity, networks, and the systems people rely on every day. Right now I'm going deeper, from Linux up through automation, cloud, and Kubernetes, toward being someone who can say of the systems they run that they built them, they run them, and they know how they fail."
    see_current_phase_on_home(
      phase: 1,
      of: 6,
      title: "Linux, Docker and LFCS"
    )
    see_none_of_these_words %w[nonprofit Michigan aspiring]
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
