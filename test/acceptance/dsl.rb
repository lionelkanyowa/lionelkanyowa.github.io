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

    def see_path_groups(expected_groups)
      groups = Drivers::SiteDriver.path_groups(@doc)
      assert_equal expected_groups.size, groups.size,
        "Expected #{expected_groups.size} path groups, got #{groups.size}"

      expected_groups.each_with_index do |(label, ids), idx|
        group = groups[idx]
        assert_includes group[:heading].to_s, label,
          "Expected group #{idx + 1} heading to include #{label.inspect}, got #{group[:heading].inspect}"
        assert_equal ids, group[:phase_ids],
          "Expected #{label} group to contain phases #{ids.inspect}, got #{group[:phase_ids].inspect}"
      end
    end

    def see_path_phases_in_order(expected_ids)
      phases = Drivers::SiteDriver.path_phases(@doc)
      assert_equal expected_ids, phases.map { |p| p[:id] },
        "Expected phases #{expected_ids.inspect} in order"
    end

    def see_phase_goals(expected_by_phase)
      phases = Drivers::SiteDriver.path_phases(@doc).each_with_object({}) { |p, h| h[p[:id]] = p }
      expected_by_phase.each do |id, expected_goals|
        phase = phases[id]
        refute_nil phase, "Expected phase #{id} on the path"
        assert_equal expected_goals.size, phase[:goals].size,
          "Expected phase #{id} to have #{expected_goals.size} goal(s), got #{phase[:goals].size}"
        expected_goals.each_with_index do |goal_name, idx|
          goal = phase[:goals][idx]
          assert_equal "Goal", goal[:label],
            "Expected phase #{id} goal #{goal_name.inspect} to carry the 'Goal' label"
          assert_includes goal[:text], goal_name,
            "Expected phase #{id} goal text #{goal[:text].inspect} to include #{goal_name.inspect}"
        end
      end
    end

    def see_no_earned_credential_claims
      body = Drivers::SiteDriver.main_text(@doc)
      refute_match(/\b(earned|passed|certified)\b/i, body,
        "Expected path page not to claim any exam is earned, passed, or certified")
    end

    def see_phase_dates(expected_by_phase)
      phases = Drivers::SiteDriver.path_phases(@doc).each_with_object({}) { |p, h| h[p[:id]] = p }
      month_year = /\b(?:January|February|March|April|May|June|July|August|September|October|November|December)\s+\d{4}\b/i

      expected_by_phase.each do |id, expected_date|
        phase = phases[id]
        refute_nil phase, "Expected phase #{id} on the path"
        if expected_date
          assert_equal expected_date, phase[:date],
            "Expected phase #{id} date to be #{expected_date.inspect}, got #{phase[:date].inspect}"
        else
          assert_nil phase[:date], "Expected phase #{id} to show no date, got #{phase[:date].inspect}"
          refute_match month_year, phase[:full_text],
            "Expected phase #{id} not to contain a date in #{phase[:full_text].inspect}"
        end
      end
    end

    def see_home_expected_date(expected_date)
      panel = Drivers::SiteDriver.home_now_panel(@doc)
      refute_nil panel, "Expected a Now panel on home"
      assert_equal expected_date, panel[:window],
        "Expected Home Now panel date to be #{expected_date.inspect}, got #{panel[:window].inspect}"
    end

    def see_no_start_dates_or_ranges
      text = Drivers::SiteDriver.body_text(@doc)
      forbidden = /\b(?:to about|from about|about 16|november 2026|february 2027|mid-february|june 2027|july to november)\b/i
      refute_match forbidden, text,
        "Expected no start date or date range phrasing on #{@current_page}"
      refute_match(/\b20\d{2}\s*(?:to|–|-)\s*(?:about\s+)?(?:[A-Z][a-z]+\s+)?20\d{2}\b/i, text,
        "Expected no date range on #{@current_page}")
    end
  end
end
