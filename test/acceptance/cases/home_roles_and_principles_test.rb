# frozen_string_literal: true

require "acceptance/test_helper"

class HomeRolesAndPrinciplesTest < AcceptanceTest
  # Scenario 18: Roles and How I work are easy to notice and tied to the path.
  def test_roles_block_ties_to_the_path_and_lists_the_roles_and_later_aim
    site_built_from :real_data
    visit :home

    see_roles_tied_to_path(
      lead: "The path above is built toward these kinds of roles.",
      roles: [
        "DevOps",
        "platform",
        "SRE",
        "cloud",
        "networking",
        "cloud security",
        "systems-side data center work"
      ],
      later: "Later: being able to choose, build, and run the technology for my own businesses."
    )
  end

  def test_how_i_work_shows_three_short_numbered_principles
    site_built_from :real_data
    visit :home

    see_numbered_principles([
      ["01", "Understand it properly", "I don't mind spending extra time on a topic if that's what it takes."],
      ["02", "Know why it works", "Learning isn't only knowing that something works."],
      ["03", "One phase at a time", "I build things myself, and write up what broke and how I fixed it."]
    ])
  end
end
