# frozen_string_literal: true

require "acceptance/test_helper"

class AboutVoiceTest < AcceptanceTest
  # Scenario 23: About reads like a person, not a résumé.
  def test_about_uses_approved_heading_and_personal_closing_without_resume_labels
    site_built_from :real_data
    visit :about

    see_about_voice(
      heading: "A little about me",
      last_paragraph: "Outside of work and learning infrastructure, I like long walks outside, usually with a camera. I work out, I spend as much time as I can with my wife, and lately a lot of my free time goes into learning about AI and agents.",
      roles: [
        "DevOps",
        "platform",
        "SRE",
        "cloud",
        "networking",
        "cloud security",
        "systems-side data center work"
      ],
      forbidden_headings: ["At a glance", "Outside of work"],
      forbidden_phrase: "Systems administration, and a longer infrastructure path"
    )
  end
end
