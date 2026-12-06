# frozen_string_literal: true

require "acceptance/test_helper"

class FeedAndSitemapTest < AcceptanceTest
  # Scenario 9: Feed and sitemap work.
  BASE_URL = "https://lionelkanyowa.com"

  POST_TITLES = {
    "#{BASE_URL}/studylog/starting-the-methods-chapter/" => "Wrapping up Variables, and starting Methods",
    "#{BASE_URL}/studylog/sharpening-my-flashcard-workflow/" => "Sharpening my flashcard workflow",
    "#{BASE_URL}/studylog/moving-to-a-terminal-workflow/" => "End-of-chapter questions, and moving to a terminal workflow",
    "#{BASE_URL}/studylog/starting-the-variables-chapter/" => "Starting the Variables chapter, and switching notes to Notion",
    "#{BASE_URL}/studylog/a-birthday-study-session/" => "A birthday study session, and finishing the chapter",
    "#{BASE_URL}/studylog/switching-to-ruby/" => "Switching to Ruby, and simplifying how I take notes",
    "#{BASE_URL}/studylog/keeping-a-study-log-in-public/" => "Why I'm keeping this study log in public"
  }.freeze

  MAIN_PAGES = [
    "#{BASE_URL}/",
    "#{BASE_URL}/about/",
    "#{BASE_URL}/journey/",
    "#{BASE_URL}/projects/",
    "#{BASE_URL}/studylog/",
    "#{BASE_URL}/videos/",
    "#{BASE_URL}/writing/"
  ].freeze

  def test_feed_lists_all_journal_posts_with_titles_and_links
    site_built_from :real_data

    see_feed_entries POST_TITLES
  end

  def test_sitemap_lists_main_pages_and_posts_and_leaves_out_resources
    site_built_from :real_data

    see_sitemap(
      includes: MAIN_PAGES + POST_TITLES.keys,
      excludes: ["#{BASE_URL}/resources/"]
    )
  end
end
