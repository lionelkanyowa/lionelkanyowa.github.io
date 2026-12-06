# frozen_string_literal: true

require "acceptance/test_helper"

class NoEmailTest < AcceptanceTest
  # Scenario 25: No email address is published.
  def test_no_email_address_or_mailto_link_appears_in_any_page_feed_or_sitemap
    site_built_from :real_data

    see_no_email_anywhere_in_built_site
  end
end
