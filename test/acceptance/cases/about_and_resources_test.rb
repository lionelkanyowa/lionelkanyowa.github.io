# frozen_string_literal: true

require "acceptance/test_helper"

class AboutAndResourcesTest < AcceptanceTest
  # Scenario 12: The old Resources address lands on About, which now has "What I'm using now".
  def test_old_resources_address_redirects_to_about
    site_built_from :real_data
    visit_path "/resources/"

    see_redirect_to(
      target_path: "/about/",
      canonical: "https://lionelkanyowa.com/about/",
      link_text: "Resources moved to About."
    )
  end

  def test_about_shows_background_credited_portrait_and_using_now_without_book_or_at_a_glance
    site_built_from :real_data
    visit :about

    see_about_facts_and_using_now(
      facts: [
        "network and systems administrator at a nonprofit in Michigan",
        "B.S. in Informatics",
        "a university in Southwest Michigan"
      ],
      credit: "Photo by Anthony Isensee.",
      using_includes: "KodeKloud",
      forbidden_headings: ["At a glance"],
      forbidden_terms: ["So Good They Can't Ignore You", "Cal Newport"]
    )
  end
end
