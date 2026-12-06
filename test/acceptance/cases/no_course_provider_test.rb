# frozen_string_literal: true

require "acceptance/test_helper"

class NoCourseProviderTest < AcceptanceTest
  # Scenario 14: No course provider name anywhere in the built site.
  def test_no_course_provider_chatbot_or_course_codes_appear_anywhere_in_built_site
    site_built_from :real_data

    see_no_course_provider_anywhere_in_built_site
  end
end
