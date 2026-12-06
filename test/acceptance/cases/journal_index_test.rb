# frozen_string_literal: true

require "acceptance/test_helper"

class JournalIndexTest < AcceptanceTest
  # Scenario 6: The journal lists every post, newest first, old addresses intact.
  EXPECTED_POSTS = [
    ["16 Aug 2026", "/studylog/starting-the-methods-chapter/"],
    ["14 Aug 2026", "/studylog/sharpening-my-flashcard-workflow/"],
    ["13 Aug 2026", "/studylog/moving-to-a-terminal-workflow/"],
    ["12 Aug 2026", "/studylog/starting-the-variables-chapter/"],
    ["11 Aug 2026", "/studylog/a-birthday-study-session/"],
    ["9 Aug 2026", "/studylog/switching-to-ruby/"],
    ["8 Aug 2026", "/studylog/keeping-a-study-log-in-public/"]
  ].freeze

  def test_journal_lists_all_seven_posts_newest_first_with_old_addresses_intact
    site_built_from :real_data
    visit :journal

    see_journal_entries_newest_first EXPECTED_POSTS
    see_no_weekly_cadence_promise
  end

  def test_journal_excerpts_come_from_each_posts_opening_lines
    site_built_from :real_data
    visit :journal

    see_excerpts_from_opening_lines(
      "/studylog/starting-the-methods-chapter/" => "Today I corrected my flashcards from the Variables chapter and stored them in Mochi.",
      "/studylog/sharpening-my-flashcard-workflow/" => "Today I started my study session by finishing the final exercise from the Variables chapter with relative ease.",
      "/studylog/moving-to-a-terminal-workflow/" => "Today I worked through the end-of-chapter questions for the Variables chapter.",
      "/studylog/starting-the-variables-chapter/" => 'Today I started working through the "Variables" chapter.',
      "/studylog/a-birthday-study-session/" => "Today was a relaxed but special day: it was my birthday!",
      "/studylog/switching-to-ruby/" => "Today was a very productive day.",
      "/studylog/keeping-a-study-log-in-public/" => "A short note on why the day-to-day of learning goes here, in the open, instead of in a private notebook."
    )
  end
end
