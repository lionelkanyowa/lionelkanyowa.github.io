# frozen_string_literal: true

require "acceptance/drivers/site_driver"

module Acceptance
  module DSL
    def site_built_from(variant)
      @site_dir = Drivers::SiteDriver.build(variant)
    end

    def visit(page)
      @current_page = page
      @doc = Drivers::SiteDriver.read_page(@site_dir, page)
    end

    def see_now_strip(phase:, of:, title:, expected: nil)
      strip = Drivers::SiteDriver.now_strip(@doc)
      refute_nil strip, "Expected a Now strip directly under the header on #{@current_page}"
      assert strip[:has_now_light], "Expected the Now light inside the Now strip on #{@current_page}"
      assert_equal "Now", strip[:status_word], "Expected the word 'Now' next to the Now light on #{@current_page}"

      expected_phase = "Phase #{phase} of #{of} · #{title}"
      assert_includes strip[:text], expected_phase,
        "Expected Now strip on #{@current_page} to include #{expected_phase.inspect}, got #{strip[:text].inspect}"

      return unless expected

      expected_date = "Expected #{expected}"
      assert_includes strip[:text], expected_date,
        "Expected Now strip on #{@current_page} to include #{expected_date.inspect}, got #{strip[:text].inspect}"
    end
  end
end
