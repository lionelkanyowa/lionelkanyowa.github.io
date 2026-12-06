# frozen_string_literal: true

require "acceptance/test_helper"

class NeutralizedPostsTest < AcceptanceTest
  # Scenario 8: The old posts no longer name the course provider.
  def test_old_posts_tags_feed_and_journal_omit_provider_and_preserve_substance
    site_built_from :real_data

    see_posts_neutralized(
      "/studylog/keeping-a-study-log-in-public/" => "honest record of the work",
      "/studylog/switching-to-ruby/" => "keep things simple with Apple Notes",
      "/studylog/a-birthday-study-session/" => "it was my birthday!",
      "/studylog/starting-the-variables-chapter/" => "I now use Notion for my question-and-answer notes.",
      "/studylog/moving-to-a-terminal-workflow/" => "editor called Micro",
      "/studylog/sharpening-my-flashcard-workflow/" => "I am making flashcard questions for active recall",
      "/studylog/starting-the-methods-chapter/" => "stored them in Mochi"
    )

    visit_path "/studylog/sharpening-my-flashcard-workflow/"
    see_headline "Sharpening my flashcard workflow"
  end
end
