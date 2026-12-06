# frozen_string_literal: true

require "acceptance/test_helper"

class VideosTest < AcceptanceTest
  # Scenario 11: The video loads only when asked.
  def test_videos_page_renders_plain_youtube_link_with_no_embedded_player
    site_built_from :real_data
    visit :videos

    see_plain_youtube_video_without_embedded_player(
      id: "O0khMFrNBFc",
      title: "I Turned My Programming Struggles into a Youtube Journey",
      meta: "January 2025 · where this started"
    )
  end
end
