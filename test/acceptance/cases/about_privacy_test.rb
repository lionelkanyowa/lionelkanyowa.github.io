# frozen_string_literal: true

require "acceptance/test_helper"

class AboutPrivacyTest < AcceptanceTest
  # Scenario 24: About shares his story without details that identify where he is from or where he studied.
  def test_site_omits_origin_and_school_names_while_about_keeps_his_education_story
    site_built_from :real_data

    see_no_identifying_details_on_any_page([
      "Zimbabwe",
      "grew up in the UK",
      "Lake Michigan College",
      "Andrews University",
      "moved to the US",
      "lived in the US"
    ])

    visit :about
    see_about_education_summary([
      "networking associate's degree at a community college",
      "B.S. in Informatics"
    ])
  end
end
