# frozen_string_literal: true

require "acceptance/test_helper"

class PathTest < AcceptanceTest
  # Scenario 5: The path lists six phases, goals labelled as goals.
  def test_path_lists_six_phases_in_order_grouped_as_core_and_specialties
    site_built_from :real_data
    visit :path

    see_path_groups(
      "Core" => [1, 2, 3],
      "Specialties" => [4, 5, 6]
    )
    see_path_phases_in_order([1, 2, 3, 4, 5, 6])
  end

  def test_path_labels_every_exam_as_a_goal_and_none_as_earned
    site_built_from :real_data
    visit :path

    see_phase_goals(
      1 => ["LFCS"],
      2 => [],
      3 => ["Terraform Associate (004)"],
      4 => ["AZ-104", "AZ-305 or SC-500"],
      5 => ["CKA"],
      6 => ["CNPE"]
    )
    see_no_earned_credential_claims
  end
end
