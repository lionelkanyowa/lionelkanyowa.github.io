# frozen_string_literal: true

require "acceptance/test_helper"

class AboutPortraitTest < AcceptanceTest
  # Scenario 22: About places the portrait after the heading.
  def test_about_portrait_comes_after_heading_before_first_paragraph_with_size_and_credit
    site_built_from :real_data
    visit :about

    see_about_portrait_after_heading(
      heading: "A little about me",
      alt: "Lionel Kanyowa smiling at a wooden counter, a camera and a coffee cup in front of him.",
      credit: "Photo by Anthony Isensee."
    )
  end
end
