# frozen_string_literal: true

require "acceptance/test_helper"

class CalmAndCleanTest < AcceptanceTest
  # Scenario 16: The site stays calm and clean.
  def test_site_is_dark_only_self_hosted_with_one_small_script_and_no_review_text
    site_built_from :real_data

    see_dark_only_self_hosted_with_one_small_script_and_no_review_text
  end

  def test_site_ships_new_favicons_and_1200_by_630_share_image
    site_built_from :real_data

    see_share_image_and_favicons
  end
end
