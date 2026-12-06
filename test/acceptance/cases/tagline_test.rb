# frozen_string_literal: true

require "acceptance/test_helper"

class TaglineTest < AcceptanceTest
  # Scenario 26: The site introduces him by the field he is moving into, not his current job title.
  def test_site_uses_infrastructure_engineering_tagline_and_keeps_job_title_only_in_about
    site_built_from :real_data
    visit :home

    see_infrastructure_tagline_and_job_title_only_in_about(
      tagline: "Infrastructure engineering",
      about_sentence: "Today I'm a network and systems administrator at a nonprofit in Michigan"
    )
  end
end
