# frozen_string_literal: true

require "acceptance/test_helper"

class HtmlProoferTest < AcceptanceTest
  # Slice 7: Internal links, images, and scripts pass html-proofer (external checks disabled).
  def test_all_internal_links_images_and_scripts_are_valid
    site_built_from :real_data

    see_all_internal_links_images_and_scripts_valid
  end
end
