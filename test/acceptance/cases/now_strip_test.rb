# frozen_string_literal: true

require "acceptance/test_helper"

class NowStripTest < AcceptanceTest
  # Scenario 2: The Now strip is on every page.
  ALL_PAGES = %i[
    home
    about
    path
    projects
    journal
    journal_post
    videos
    writing
    not_found
  ].freeze

  def test_the_now_strip_is_on_every_page
    site_built_from :real_data

    ALL_PAGES.each do |page|
      visit page
      see_now_strip(
        phase: 1,
        of: 6,
        title: "Linux, Docker and LFCS",
        expected: "March 2027"
      )
    end
  end
end
