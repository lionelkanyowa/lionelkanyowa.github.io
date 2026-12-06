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

    def see_identity(name:, role: nil)
      brand = Drivers::SiteDriver.header_brand(@doc)
      assert_equal name, brand, "Expected brand to show #{name.inspect}, got #{brand.inspect}"
      return unless role

      body = Drivers::SiteDriver.main_text(@doc)
      assert_includes body.downcase, role.downcase,
        "Expected #{@current_page} to state #{role.inspect}"
    end

    def see_intro(expected_intro)
      actual = Drivers::SiteDriver.home_intro(@doc)
      assert_equal expected_intro, actual,
        "Expected intro #{expected_intro.inspect} on #{@current_page}, got #{actual.inspect}"
    end

    def see_none_of_these_words(words)
      text = Drivers::SiteDriver.body_text(@doc)
      words.each do |word|
        refute_match(/\b#{Regexp.escape(word)}\b/i, text,
          "Expected #{@current_page} not to mention #{word.inspect}")
      end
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
        refute_empty entry[:meta].to_s, "Expected #{label} doorway to include a description line"
      end
    end

    def see_doorway_lines(expected_by_label)
      doorways = Drivers::SiteDriver.home_doorways(@doc)
      expected_by_label.each do |label, expected_line|
        entry = doorways[label]
        refute_nil entry, "Expected a #{label.inspect} doorway on home"
        assert_equal expected_line, entry[:meta],
          "Expected #{label} doorway line to be #{expected_line.inspect}, got #{entry[:meta].inspect}"
      end
    end

    def see_no_bare_doorway_counts
      doorways_text = Drivers::SiteDriver.home_doorways(@doc).values.map { |d| d[:meta] }.join(" ")
      ["6 phases · 1 now", "7 entries", "1 video"].each do |bare_count|
        refute_includes doorways_text, bare_count,
          "Expected home doorways not to show bare count #{bare_count.inspect}"
      end
    end

    def see_roles_tied_to_path(lead:, roles:, later:)
      block = Drivers::SiteDriver.home_roles_block(@doc)
      refute_nil block, "Expected Roles block on home"
      assert_equal lead, block[:lead],
        "Expected Roles lead line #{lead.inspect}, got #{block[:lead].inspect}"
      assert_equal roles, block[:roles],
        "Expected role list #{roles.inspect}, got #{block[:roles].inspect}"
      assert_equal later, block[:later],
        "Expected later aim line #{later.inspect}, got #{block[:later].inspect}"
    end

    def see_numbered_principles(expected_principles)
      items = Drivers::SiteDriver.home_principles(@doc)
      assert_equal expected_principles.size, items.size,
        "Expected #{expected_principles.size} numbered principles under How I work, got #{items.size}"

      expected_principles.each_with_index do |(num, first_line, support), idx|
        item = items[idx]
        assert_equal num, item[:num], "Expected principle #{idx + 1} numeral #{num.inspect}, got #{item[:num].inspect}"
        assert_includes item[:title].to_s, first_line,
          "Expected principle #{num} first line to include #{first_line.inspect}, got #{item[:title].inspect}"
        assert_equal support, item[:body],
          "Expected principle #{num} support line #{support.inspect}, got #{item[:body].inspect}"
      end
    end

    def see_footer_social(heading:, profiles:)
      social = Drivers::SiteDriver.footer_social(@doc)
      refute_nil social, "Expected a footer social section"
      assert_equal heading, social[:heading],
        "Expected footer social heading #{heading.inspect}, got #{social[:heading].inspect}"
      refute_equal "Elsewhere", social[:heading]

      by_name = social[:links].each_with_object({}) { |l, h| h[l[:name]] = l }
      assert_equal profiles.size, social[:links].size,
        "Expected #{profiles.size} social profile links in footer, got #{social[:links].size}"

      profiles.each do |name, expected_href|
        link = by_name[name]
        refute_nil link, "Expected footer social link named #{name.inspect} (found: #{by_name.keys.inspect})"
        assert_equal expected_href, link[:href], "Expected #{name} link to point to #{expected_href.inspect}"
        assert link[:has_svg], "Expected #{name} footer link to render an inline SVG icon"
        refute_empty link[:aria_label].to_s, "Expected #{name} footer icon link to have an accessible aria-label"
      end
    end

    def see_phase_summary_without_goals(phase_id, expected_summary)
      phase = Drivers::SiteDriver.path_phases(@doc).find { |p| p[:id] == phase_id }
      refute_nil phase, "Expected phase #{phase_id} on the path"
      assert_equal expected_summary, phase[:summary],
        "Expected phase #{phase_id} summary to be #{expected_summary.inspect}, got #{phase[:summary].inspect}"
      assert_empty phase[:goals],
        "Expected phase #{phase_id} to have no Goal label, got #{phase[:goals].inspect}"
    end

    def see_no_internal_roadmap_hedges(phrases)
      body = Drivers::SiteDriver.main_text(@doc)
      phrases.each do |phrase|
        refute_match(/#{Regexp.escape(phrase)}/i, body,
          "Expected #{@current_page} not to include internal-decision wording #{phrase.inspect}")
      end
    end

    def see_home_phase_note(expected_note, expected_date:)
      panel = Drivers::SiteDriver.home_now_panel(@doc)
      refute_nil panel, "Expected a Now panel on home"
      assert_equal expected_note, panel[:note],
        "Expected Home Phase 1 note to be #{expected_note.inspect}, got #{panel[:note].inspect}"
      refute_match(/\b(?:January|February|March|April|May|June|July|August|September|October|November|December)\b|\b20\d{2}\b/i,
        panel[:note].to_s,
        "Expected Home Phase 1 note not to contain a month or year: #{panel[:note].inspect}")
      assert_equal "Expected #{expected_date}", panel[:window],
        "Expected Home Now panel to show 'Expected #{expected_date}' under the note, got #{panel[:window].inspect}"
    end

    def see_no_disclaimer_wording_on_any_page(phrases)
      pages = Drivers::SiteDriver.built_html_pages(@site_dir)
      refute_empty pages, "Expected built HTML pages in #{@site_dir}"

      pages.each do |page|
        phrases.each do |phrase|
          pattern = /#{Regexp.escape(phrase)}/i
          refute_match pattern, page[:text],
            "Expected #{page[:path]} visible text not to contain disclaimer wording #{phrase.inspect}"
          refute_match pattern, page[:attributes],
            "Expected #{page[:path]} attributes (such as aria-label) not to contain disclaimer wording #{phrase.inspect}"
        end
      end
    end

    def see_journal_entries_newest_first(expected_entries)
      entries = Drivers::SiteDriver.journal_entries(@doc)
      assert_equal expected_entries.size, entries.size,
        "Expected #{expected_entries.size} journal entries, got #{entries.size}"

      expected_entries.each_with_index do |(expected_date, expected_href), idx|
        entry = entries[idx]
        assert_equal expected_date, entry[:date],
          "Expected entry #{idx + 1} date #{expected_date.inspect}, got #{entry[:date].inspect}"
        assert_equal expected_href, entry[:href],
          "Expected entry #{idx + 1} link #{expected_href.inspect}, got #{entry[:href].inspect}"

        post_doc = Drivers::SiteDriver.read_path(@site_dir, expected_href)
        refute_nil post_doc.at_css("main h1"), "Expected #{expected_href} to open as a built post page"
      end
    end

    def see_excerpts_from_opening_lines(expected_excerpts)
      by_href = Drivers::SiteDriver.journal_entries(@doc).each_with_object({}) { |e, h| h[e[:href]] = e }
      expected_excerpts.each do |href, expected_snippet|
        entry = by_href[href]
        refute_nil entry, "Expected journal entry for #{href}"
        assert_includes entry[:excerpt].to_s, expected_snippet,
          "Expected excerpt for #{href} to include #{expected_snippet.inspect}, got #{entry[:excerpt].inspect}"
      end
    end

    def visit_path(url_path)
      @current_page = url_path
      @doc = Drivers::SiteDriver.read_path(@site_dir, url_path)
    end

    def see_post(title:, date:, body_includes:, prev_href:, next_href:, lead_image: nil)
      post = Drivers::SiteDriver.post_details(@doc)
      refute_nil post, "Expected a journal post article on #{@current_page}"
      assert_equal title, post[:title], "Expected post title #{title.inspect}, got #{post[:title].inspect}"
      assert_equal date, post[:date], "Expected post date #{date.inspect}, got #{post[:date].inspect}"
      assert_includes post[:body], body_includes, "Expected post body to include #{body_includes.inspect}"
      assert_includes post[:crumb_text].to_s, "Journal", "Expected back link to say 'Journal', got #{post[:crumb_text].inspect}"
      assert_equal "/studylog/", post[:crumb_href], "Expected back link to point to /studylog/"
      assert_equal "Share on LinkedIn", post[:share_text], "Expected plain 'Share on LinkedIn' link, got #{post[:share_text].inspect}"
      assert_includes post[:share_href].to_s, "linkedin.com/sharing/share-offsite/", "Expected LinkedIn share URL"
      refute post[:share_has_svg], "Expected 'Share on LinkedIn' to be a plain text link without an icon"

      if lead_image
        assert_equal lead_image, post[:lead_image_src], "Expected lead image #{lead_image.inspect}"
      else
        assert_nil post[:lead_image_src], "Expected no lead image on #{@current_page}"
      end

      if prev_href
        assert_equal prev_href, post[:prev_href], "Expected previous entry link #{prev_href.inspect}"
      else
        assert_nil post[:prev_href], "Expected no previous entry link on first post"
        assert_includes post[:pager_text], "This is the first entry."
      end

      if next_href
        assert_equal next_href, post[:next_href], "Expected next entry link #{next_href.inspect}"
      else
        assert_nil post[:next_href], "Expected no next entry link on latest post"
      end
    end

    def see_no_weekly_cadence_promise
      text = Drivers::SiteDriver.main_text(@doc)
      refute_match(/\bweekly\b/i, text, "Expected journal index not to promise weekly posts")
    end

    def see_writing_hidden_from_navigation_home_and_footer
      refute_includes Drivers::SiteDriver.header_nav_labels(@doc), "Writing",
        "Expected Writing not to appear in the header navigation"
      refute_includes Drivers::SiteDriver.home_doorways(@doc).keys, "Writing",
        "Expected Writing not to appear in the home doorways when there are no articles"
      refute_includes Drivers::SiteDriver.footer_page_links(@doc).keys, "Writing",
        "Expected Writing not to appear in the footer Pages list when there are no articles"
    end

    def see_writing_empty_state(expected_snippet)
      note = Drivers::SiteDriver.empty_state_note(@doc)
      refute_nil note, "Expected an empty-state panel on Writing"
      assert_includes note, expected_snippet,
        "Expected Writing empty state to include #{expected_snippet.inspect}, got #{note.inspect}"
      assert_empty Drivers::SiteDriver.writing_essays(@doc),
        "Expected no essay items on Writing when articles.yml is empty"
    end

    def see_writing_in_home_and_footer_but_not_header
      refute_includes Drivers::SiteDriver.header_nav_labels(@doc), "Writing",
        "Expected Writing never to appear in the header navigation"
      doorway = Drivers::SiteDriver.home_doorways(@doc)["Writing"]
      refute_nil doorway, "Expected Writing doorway on home when an article exists"
      assert_equal "/writing/", doorway[:href]
      footer_links = Drivers::SiteDriver.footer_page_links(@doc)
      assert_equal "/writing/", footer_links["Writing"],
        "Expected Writing link in footer Pages list when an article exists"
    end

    def see_writing_article(title:, href:)
      essays = Drivers::SiteDriver.writing_essays(@doc)
      assert_equal 1, essays.size, "Expected 1 essay listed on Writing, got #{essays.size}"
      essay = essays.first
      assert_equal title, essay[:title], "Expected essay title #{title.inspect}, got #{essay[:title].inspect}"
      assert_equal href, essay[:href], "Expected essay link #{href.inspect}, got #{essay[:href].inspect}"
      assert_includes essay[:where].to_s, "Medium", "Expected essay entry to indicate Medium"
    end

    def see_plain_youtube_video_without_embedded_player(id:, title:, meta:)
      assert_equal 0, Drivers::SiteDriver.iframe_count(@doc),
        "Expected no embedded iframe on #{@current_page} before interaction"

      cards = Drivers::SiteDriver.video_cards(@doc)
      assert_equal 1, cards.size, "Expected 1 video card on Videos, got #{cards.size}"
      card = cards.first
      expected_url = "https://www.youtube.com/watch?v=#{id}"
      assert_equal id, card[:id]
      assert_equal expected_url, card[:media_href], "Expected video thumbnail to link to #{expected_url}"
      assert_equal expected_url, card[:title_href], "Expected video title to link to #{expected_url}"
      assert_equal title, card[:title], "Expected video title #{title.inspect}, got #{card[:title].inspect}"
      assert_equal meta, card[:meta], "Expected video meta #{meta.inspect}, got #{card[:meta].inspect}"
    end

    def see_projects_empty_state(label:, note:, forbidden_terms:)
      empty_text = Drivers::SiteDriver.empty_state_note(@doc)
      refute_nil empty_text, "Expected an empty-state panel on Projects"
      assert_includes empty_text, label,
        "Expected Projects empty state to include #{label.inspect}, got #{empty_text.inspect}"
      assert_includes empty_text, note,
        "Expected Projects empty state to include #{note.inspect}, got #{empty_text.inspect}"

      body = Drivers::SiteDriver.main_text(@doc)
      forbidden_terms.each do |term|
        refute_match(/#{Regexp.escape(term)}/i, body,
          "Expected Projects not to list invented projects, hardware, or tools (#{term.inspect})")
      end

      refute Drivers::SiteDriver.main_links(@doc).any? { |href| href.to_s.include?("github.com") },
        "Expected Projects empty state not to show a GitHub-link button"
    end

    def see_redirect_to(target_path:, canonical:, link_text:)
      details = Drivers::SiteDriver.redirect_page_details(@doc)
      assert_match(/\A0;\s*url=#{Regexp.escape(target_path)}\z/i, details[:refresh].to_s,
        "Expected meta refresh to #{target_path.inspect}, got #{details[:refresh].inspect}")
      assert_equal canonical, details[:canonical],
        "Expected canonical URL #{canonical.inspect}, got #{details[:canonical].inspect}"
      assert_includes details[:robots].to_s.downcase, "noindex",
        "Expected redirect page to be marked noindex, got #{details[:robots].inspect}"
      assert_equal target_path, details[:link_href],
        "Expected visible link to point to #{target_path.inspect}"
      assert_equal link_text, details[:link_text],
        "Expected visible link text #{link_text.inspect}, got #{details[:link_text].inspect}"
      refute details[:has_shell], "Expected redirect page to have no header, strip, or footer"
    end

    def see_about_facts_and_using_now(facts:, credit:, using_includes:, forbidden_headings:, forbidden_terms:)
      body = Drivers::SiteDriver.main_text(@doc)
      facts.each do |fact|
        assert_match(/#{Regexp.escape(fact)}/i, body,
          "Expected About page to include #{fact.inspect}")
      end

      captions = @doc.css("main figcaption").map { |c| c.text.gsub(/\s+/, " ").strip }
      assert_includes captions, credit,
        "Expected About portrait to carry credit #{credit.inspect}, got #{captions.inspect}"

      using = Drivers::SiteDriver.about_using_section(@doc)
      refute_nil using, "Expected a 'What I'm using now' section on About"
      assert_equal "What I'm using now", using[:heading]
      assert_equal 1, using[:items].size,
        "Expected 1 row in 'What I'm using now', got #{using[:items].inspect}"
      assert_includes using[:items].first, using_includes,
        "Expected 'What I'm using now' to mention #{using_includes.inspect}, got #{using[:items].first.inspect}"

      headings = Drivers::SiteDriver.about_headings(@doc)
      forbidden_headings.each do |forbidden|
        refute headings.any? { |h| h.casecmp?(forbidden) },
          "Expected About not to have a section labelled #{forbidden.inspect}"
      end
      forbidden_terms.each do |term|
        refute_match(/#{Regexp.escape(term)}/i, body,
          "Expected About not to include #{term.inspect}")
      end
    end

    def see_about_portrait_after_heading(heading:, alt:, credit:)
      portraits = Drivers::SiteDriver.about_portraits(@doc)
      assert_equal 1, portraits.size,
        "Expected 1 portrait figure on About, got #{portraits.size}"

      lead = portraits.first
      assert_equal alt, lead[:alt], "Expected portrait alt #{alt.inspect}, got #{lead[:alt].inspect}"
      assert_equal credit, lead[:caption], "Expected portrait credit #{credit.inspect}, got #{lead[:caption].inspect}"
      refute_empty lead[:width].to_s, "Expected About lead portrait width attribute to be set"
      refute_empty lead[:height].to_s, "Expected About lead portrait height attribute to be set"
      refute_equal "lazy", lead[:loading], "Expected About lead portrait not to load lazily"

      order = Drivers::SiteDriver.about_source_order(@doc)
      heading_idx = order.index { |kind, text| kind == :heading && text == heading }
      portrait_idx = order.index { |kind, _| kind == :portrait }
      first_para_idx = order.index { |kind, _| kind == :paragraph }
      using_idx = order.index { |kind, _| kind == :using_heading }

      refute_nil heading_idx, "Expected heading #{heading.inspect} on About"
      refute_nil portrait_idx, "Expected portrait figure on About"
      refute_nil first_para_idx, "Expected body paragraphs on About"
      refute_nil using_idx, "Expected 'What I'm using now' section on About"

      assert_operator heading_idx, :<, portrait_idx,
        "Expected portrait to come after heading #{heading.inspect} in source order"
      assert_operator portrait_idx, :<, first_para_idx,
        "Expected portrait to come before the first paragraph in source order"

      last_portrait_idx = order.rindex { |kind, _| kind == :portrait }
      assert_operator last_portrait_idx, :<, using_idx,
        "Expected no portrait after 'What I'm using now'"
    end

    def see_about_voice(heading:, last_paragraph:, roles:, forbidden_headings:, forbidden_phrase:)
      assert_equal heading, Drivers::SiteDriver.headline(@doc),
        "Expected About heading #{heading.inspect}, got #{Drivers::SiteDriver.headline(@doc).inspect}"

      paragraphs = Drivers::SiteDriver.about_body_paragraphs(@doc)
      refute_empty paragraphs, "Expected About body paragraphs"
      assert_equal last_paragraph, paragraphs.last,
        "Expected last About paragraph to be #{last_paragraph.inspect}, got #{paragraphs.last.inspect}"

      assert_equal roles, Drivers::SiteDriver.about_role_chips(@doc),
        "Expected About to reuse the seven Home role chips"

      headings = Drivers::SiteDriver.about_headings(@doc)
      forbidden_headings.each do |forbidden|
        refute headings.any? { |h| h.casecmp?(forbidden) },
          "Expected About not to have a section labelled #{forbidden.inspect}"
      end

      raw = Drivers::SiteDriver.read_raw_file(@site_dir, "about/index.html")
      refute_match(/#{Regexp.escape(forbidden_phrase)}/i, raw,
        "Expected #{forbidden_phrase.inspect} not to appear anywhere on About (including metadata)")
    end

    def see_no_identifying_details_on_any_page(phrases)
      pages = Drivers::SiteDriver.built_html_pages(@site_dir)
      refute_empty pages, "Expected built HTML pages in #{@site_dir}"

      pages.each do |page|
        phrases.each do |phrase|
          pattern = /#{Regexp.escape(phrase)}/i
          refute_match pattern, page[:text],
            "Expected #{page[:path]} visible text not to include identifying detail #{phrase.inspect}"
          refute_match pattern, page[:attributes],
            "Expected #{page[:path]} labels or metadata not to include identifying detail #{phrase.inspect}"
        end
      end
    end

    def see_about_education_summary(expected_phrases)
      body = Drivers::SiteDriver.main_text(@doc)
      expected_phrases.each do |phrase|
        assert_match(/#{Regexp.escape(phrase)}/i, body,
          "Expected About to retain #{phrase.inspect}")
      end
    end

    def see_no_email_anywhere_in_built_site
      files = Drivers::SiteDriver.built_pages_feed_and_sitemap(@site_dir)
      refute_empty files, "Expected built pages, feed, and sitemap in #{@site_dir}"

      email_pattern = /\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b/i
      files.each do |file|
        refute_match(/mailto:/i, file[:raw],
          "Expected #{file[:path]} not to contain any mailto: link")
        refute_match email_pattern, file[:raw],
          "Expected #{file[:path]} not to publish any email address"
      end
    end

    def see_no_course_provider_anywhere_in_built_site
      files = Drivers::SiteDriver.built_text_files(@site_dir)
      refute_empty files, "Expected built text files in #{@site_dir}"

      provider_pattern = /launch ?school|launchschool|launch-school|lsbot/i
      course_code_pattern = /\b(?:RB|PY|JS|LS|TS)\d{3}\b/
      files.each do |file|
        refute_match provider_pattern, file[:raw],
          "Expected #{file[:path]} not to name the course provider or chatbot"
        refute_match course_code_pattern, file[:raw],
          "Expected #{file[:path]} not to contain old course codes"
      end
    end

    def see_no_lab_gear_anywhere_in_built_site(terms)
      files = Drivers::SiteDriver.built_text_files(@site_dir)
      refute_empty files, "Expected built text files in #{@site_dir}"

      pattern = Regexp.union(terms.map { |t| /#{Regexp.escape(t)}/i })
      files.each do |file|
        refute_match pattern, file[:raw],
          "Expected #{file[:path]} not to contain lab gear terms"
      end
    end

    def see_dark_only_self_hosted_with_one_small_script_and_no_review_text
      css = Drivers::SiteDriver.read_raw_file(@site_dir, "assets/css/main.css")
      assert_includes css, "color-scheme: dark", "Expected stylesheet to declare dark color-scheme"
      refute_match(/prefers-color-scheme:\s*light|data-theme/i, css,
        "Expected stylesheet to be dark only with no light theme or theme switch")

      pages = Drivers::SiteDriver.built_html_pages(@site_dir)
      review_pattern = /\[VERIFY\]|\b(?:placeholder|lorem|mock|specimen)\b/i
      pages.each do |page|
        refute_match(/data-theme|theme-toggle/i, page[:attributes],
          "Expected #{page[:path]} not to contain a theme switch")
        refute_match review_pattern, page[:text],
          "Expected #{page[:path]} not to contain review or placeholder text"
      end

      Drivers::SiteDriver.external_resource_urls(@site_dir).each do |rel_path, url|
        assert_match(%r{\Ahttps://(?:lionelkanyowa\.com|i\.ytimg\.com)/}i, url,
          "Expected #{rel_path} to load only self-hosted assets or i.ytimg.com thumbnails, found #{url}")
      end

      scripts = Drivers::SiteDriver.built_scripts(@site_dir)
      assert_equal 1, scripts.size, "Expected 1 small script in assets/js, got #{scripts.inspect}"
      assert_equal "assets/js/site.js", scripts.first[:path]
      assert_operator scripts.first[:bytes], :<, 2048,
        "Expected site.js to stay small (< 2 KB), got #{scripts.first[:bytes]} bytes"
    end

    def see_share_image_and_favicons
      assert_equal [1200, 630], Drivers::SiteDriver.png_dimensions(@site_dir, "assets/images/og-image.png"),
        "Expected assets/images/og-image.png to be 1200x630"
      assert_equal [16, 16], Drivers::SiteDriver.png_dimensions(@site_dir, "assets/images/favicons/favicon-16x16.png")
      assert_equal [32, 32], Drivers::SiteDriver.png_dimensions(@site_dir, "assets/images/favicons/favicon-32x32.png")
      assert_equal [180, 180], Drivers::SiteDriver.png_dimensions(@site_dir, "assets/images/favicons/apple-touch-icon.png")

      favicon_svg = Drivers::SiteDriver.read_raw_file(@site_dir, "favicon.svg")
      assert_includes favicon_svg, "#0B1016", "Expected favicon.svg to use the new ground colour #0B1016"
      assert_includes favicon_svg, "#3ED0C8", "Expected favicon.svg to use the new accent colour #3ED0C8"
      refute_includes favicon_svg, "#9A4316", "Expected favicon.svg not to use the old orange colour"
    end

    def see_infrastructure_tagline_and_job_title_only_in_about(tagline:, about_sentence:)
      assert_equal tagline, Drivers::SiteDriver.home_hero_label(@doc),
        "Expected Home hero label to be #{tagline.inspect}"
      assert_equal tagline, Drivers::SiteDriver.footer_tagline(@doc),
        "Expected footer tagline to be #{tagline.inspect}"

      job_title_pattern = /network and systems administrat(?:ion|or)/i
      hits = []

      Drivers::SiteDriver.built_html_pages(@site_dir).each do |page|
        page[:text].scan(job_title_pattern) { hits << [page[:path], :text] }
        page[:attributes].scan(job_title_pattern) { hits << [page[:path], :attribute] }
      end

      %w[feed.xml assets/images/og-image.svg].each do |rel_path|
        raw = Drivers::SiteDriver.read_raw_file(@site_dir, rel_path)
        raw.scan(job_title_pattern) { hits << [rel_path, :raw] }
      end

      assert_equal [["about/index.html", :text]], hits,
        "Expected 'network and systems administration/administrator' to appear only once in About body text, got #{hits.inspect}"

      about_doc = Drivers::SiteDriver.read_page(@site_dir, :about)
      assert_includes Drivers::SiteDriver.main_text(about_doc), about_sentence,
        "Expected About story to keep #{about_sentence.inspect}"
      assert_equal tagline, Drivers::SiteDriver.footer_tagline(about_doc),
        "Expected About footer tagline to be #{tagline.inspect}"
    end

    def see_all_internal_links_images_and_scripts_valid
      Drivers::SiteDriver.check_html_proofer(@site_dir)
      assert true
    end

    def see_posts_neutralized(expected_day_facts)
      provider_pattern = /launch ?school|launchschool|launch-school|lsbot/i

      journal_raw = Drivers::SiteDriver.read_raw_file(@site_dir, "studylog/index.html")
      refute_match provider_pattern, journal_raw,
        "Expected journal list not to name the course provider or chatbot"

      feed_raw = Drivers::SiteDriver.read_raw_file(@site_dir, "feed.xml")
      refute_match provider_pattern, feed_raw,
        "Expected feed (including post bodies and tags) not to name the course provider or chatbot"

      expected_day_facts.each do |url_path, expected_fact|
        rel = File.join(url_path.sub(%r{\A/}, ""), "index.html")
        raw = Drivers::SiteDriver.read_raw_file(@site_dir, rel)
        refute_match provider_pattern, raw,
          "Expected post #{url_path} not to name the course provider or chatbot"

        post = Drivers::SiteDriver.post_details(Drivers::SiteDriver.read_path(@site_dir, url_path))
        assert_includes post[:body], expected_fact,
          "Expected post #{url_path} to preserve what happened that day (#{expected_fact.inspect})"
      end
    end

    def see_feed_entries(expected_by_href)
      entries = Drivers::SiteDriver.feed_entries(@site_dir)
      assert_equal expected_by_href.size, entries.size,
        "Expected #{expected_by_href.size} entries in feed.xml, got #{entries.size}"

      by_href = entries.each_with_object({}) { |e, h| h[e[:href]] = e[:title] }
      expected_by_href.each do |href, expected_title|
        actual_title = by_href[href]
        refute_nil actual_title, "Expected feed.xml to list #{href}"
        assert_equal expected_title, actual_title.tr("\u2019", "'"),
          "Expected feed entry #{href} title #{expected_title.inspect}, got #{actual_title.inspect}"
      end
    end

    def see_sitemap(includes:, excludes:)
      urls = Drivers::SiteDriver.sitemap_urls(@site_dir)
      includes.each do |url|
        assert_includes urls, url, "Expected sitemap.xml to include #{url}"
      end
      excludes.each do |url|
        refute_includes urls, url, "Expected sitemap.xml to exclude #{url}"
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

    def see_home_next_phase(phase:, title:)
      text = Drivers::SiteDriver.home_next_text(@doc)
      refute_nil text, "Expected a Next block on home"
      expected = "Next is Phase #{phase}, #{title}."
      assert_includes text, expected,
        "Expected Home Next block to include #{expected.inspect}, got #{text.inspect}"
    end

    def see_route_states(expected_by_phase)
      expected_by_phase.each do |id, expected_word|
        item = Drivers::SiteDriver.route_phase(@doc, id)
        refute_nil item, "Expected phase #{id} on the Home route"
        assert_equal expected_word, item[:status_word],
          "Expected Home route phase #{id} to say #{expected_word.inspect}, got #{item[:status_word].inspect}"
        assert_includes item[:light_classes], expected_light_class(expected_word),
          "Expected Home route phase #{id} to have #{expected_light_class(expected_word)}, got #{item[:light_classes].inspect}"
      end
    end

    def see_path_states(expected_by_phase)
      phases = Drivers::SiteDriver.path_phases(@doc).each_with_object({}) { |p, h| h[p[:id]] = p }
      expected_by_phase.each do |id, expected_word|
        phase = phases[id]
        refute_nil phase, "Expected phase #{id} on the path"
        assert_equal expected_word, phase[:status_word],
          "Expected path phase #{id} to say #{expected_word.inspect}, got #{phase[:status_word].inspect}"
        assert_includes phase[:light_classes], expected_light_class(expected_word),
          "Expected path phase #{id} to have #{expected_light_class(expected_word)}, got #{phase[:light_classes].inspect}"
      end
    end

    def see_phase_one_is_no_longer_current
      refute Drivers::SiteDriver.any_phase_marked_current?(@doc, 1),
        "Expected Phase 1 not to be marked current on #{@current_page}"
      refute_includes Drivers::SiteDriver.body_text(@doc), "Phase 1 of 6",
        "Expected #{@current_page} not to say 'Phase 1 of 6' once Phase 2 is current"
    end

    private

    def expected_light_class(status_word)
      {
        "Done" => "light--done",
        "Now" => "light--now",
        "Next" => "light--next",
        "Later" => "light--later"
      }.fetch(status_word)
    end
  end
end
