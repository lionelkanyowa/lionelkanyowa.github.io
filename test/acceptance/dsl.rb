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

    def see_identity(name:, role:)
      brand = Drivers::SiteDriver.header_brand(@doc)
      assert_equal name, brand, "Expected brand to show #{name.inspect}, got #{brand.inspect}"

      body = Drivers::SiteDriver.main_text(@doc)
      assert_includes body.downcase, role.downcase,
        "Expected #{@current_page} to state #{role.inspect}"
    end

    def see_headline(expected_headline)
      actual = Drivers::SiteDriver.headline(@doc)
      assert_equal expected_headline, actual,
        "Expected headline #{expected_headline.inspect} on #{@current_page}, got #{actual.inspect}"
    end

    def see_current_phase_on_home(phase:, of:, title:)
      panel = Drivers::SiteDriver.home_now_panel(@doc)
      refute_nil panel, "Expected a Now panel on home"
      assert panel[:has_now_light], "Expected the Now light inside the Home Now panel"
      assert_equal "Now", panel[:status_word], "Expected status 'Now' in the Home Now panel"
      assert_includes panel[:text], "Phase #{phase} of #{of}",
        "Expected Home Now panel to show 'Phase #{phase} of #{of}', got #{panel[:text].inspect}"
      assert_equal title, panel[:heading],
        "Expected Home Now panel title #{title.inspect}, got #{panel[:heading].inspect}"

      route_item = Drivers::SiteDriver.route_phase(@doc, phase)
      refute_nil route_item, "Expected phase #{phase} in the Home compact route"
      assert_equal "current", route_item[:status_attr]
      assert route_item[:has_now_light], "Expected phase #{phase} to have the Now light on the route"
      assert_equal "Now", route_item[:status_word]
      assert_equal title, route_item[:title]
    end

    def see_home_doorways(expected_links)
      doorways = Drivers::SiteDriver.home_doorways(@doc)
      expected_links.each do |label, href|
        entry = doorways[label]
        refute_nil entry, "Expected a #{label.inspect} doorway on home (found: #{doorways.keys.inspect})"
        assert_equal href, entry[:href], "Expected #{label} doorway to link to #{href.inspect}"
        refute_empty entry[:meta].to_s, "Expected #{label} doorway to include a mono summary label"
      end
    end
  end
end
