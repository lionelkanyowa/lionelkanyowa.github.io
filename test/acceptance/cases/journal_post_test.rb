# frozen_string_literal: true

require "acceptance/test_helper"

class JournalPostTest < AcceptanceTest
  # Scenario 7: A post reads on its own.
  def test_first_entry_reads_on_its_own_with_journal_link_share_and_next_entry
    site_built_from :real_data
    visit_path "/studylog/keeping-a-study-log-in-public/"

    see_post(
      title: "Why I'm keeping this study log in public",
      date: "8 Aug 2026",
      body_includes: "A short note to start, since this is the first entry.",
      prev_href: nil,
      next_href: "/studylog/switching-to-ruby/"
    )
  end

  def test_middle_entry_shows_lead_image_and_both_previous_and_next_entries
    site_built_from :real_data
    visit_path "/studylog/switching-to-ruby/"

    see_post(
      title: "Switching to Ruby, and simplifying how I take notes",
      date: "9 Aug 2026",
      body_includes: "Today was a very productive day.",
      lead_image: "/assets/images/studylog/2026-08-09-study-notes.jpg",
      prev_href: "/studylog/keeping-a-study-log-in-public/",
      next_href: "/studylog/a-birthday-study-session/"
    )
  end
end
