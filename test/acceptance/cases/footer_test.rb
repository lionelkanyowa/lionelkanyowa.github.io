# frozen_string_literal: true

require "acceptance/test_helper"

class FooterTest < AcceptanceTest
  # Scenario 19 (amended): The footer is where you can also find him.
  def test_footer_shows_you_can_also_find_me_with_six_named_profile_icons
    site_built_from :real_data
    visit :home

    see_footer_social(
      heading: "You can also find me",
      profiles: {
        "GitHub" => "https://github.com/lionelkanyowa",
        "LinkedIn" => "https://linkedin.com/in/lionel-kanyowa",
        "X" => "https://x.com/lionelkanyowa",
        "Instagram" => "https://www.instagram.com/lionelkanyowa/",
        "YouTube" => "https://www.youtube.com/@lionelkanyowa",
        "Medium" => "https://medium.com/@lionelkanyowa"
      }
    )
  end
end
