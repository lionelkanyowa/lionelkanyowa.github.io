# frozen_string_literal: true

require "acceptance/test_helper"

class WritingTest < AcceptanceTest
  # Scenario 10: Writing shows only when there is something to show.
  def test_writing_is_hidden_when_empty_and_page_shows_plain_none_yet_note
    site_built_from :real_data

    visit :home
    see_writing_hidden_from_navigation_home_and_footer

    visit :writing
    see_writing_empty_state("Longer essays will be published on Medium and listed here when the first one is up.")
  end

  def test_writing_appears_in_home_and_footer_and_lists_article_when_one_exists
    site_built_from :one_article

    visit :home
    see_writing_in_home_and_footer_but_not_header

    visit :writing
    see_writing_article(
      title: "Notes on building a Linux baseline",
      href: "https://medium.com/@lionelkanyowa/notes-on-building-a-linux-baseline"
    )
  end
end
