# frozen_string_literal: true

require "fileutils"
require "html-proofer"
require "open3"
require "rbconfig"
require "nokogiri"

module Acceptance
  module Drivers
    module SiteDriver
      ROOT = File.expand_path("../../..", __dir__)

      PAGES = {
        home: "index.html",
        about: "about/index.html",
        path: "journey/index.html",
        projects: "projects/index.html",
        journal: "studylog/index.html",
        journal_post: "studylog/keeping-a-study-log-in-public/index.html",
        videos: "videos/index.html",
        writing: "writing/index.html",
        not_found: "404.html"
      }.freeze

      FIXTURES = {
        phase_2_current: "phase_2_current",
        one_article: "one_article"
      }.freeze

      @built_sites = {}

      class << self
        def build(variant = :real_data)
          return @built_sites[variant] if @built_sites.key?(variant)

          if variant == :real_data
            run_jekyll_build
            @built_sites[variant] = File.join(ROOT, "_site")
          elsif FIXTURES.key?(variant)
            @built_sites[variant] = build_fixture(FIXTURES[variant])
          else
            raise ArgumentError, "Unknown site variant: #{variant.inspect}"
          end
        end

        def build_fixture(name)
          base = File.join(ROOT, "tmp", "fixtures", name)
          data_dir = File.join(base, "data")
          dest_dir = File.join(base, "_site")
          config_path = File.join(base, "config.yml")

          FileUtils.rm_rf(base)
          FileUtils.mkdir_p(data_dir)
          FileUtils.cp_r(Dir.glob(File.join(ROOT, "_data", "*")), data_dir)
          FileUtils.cp_r(Dir.glob(File.join(ROOT, "test", "fixtures", name, "*")), data_dir)

          rel_data_dir = File.join("tmp", "fixtures", name, "data")
          File.write(config_path, "data_dir: #{rel_data_dir}\n")

          run_jekyll_build("--config", "_config.yml,#{config_path}", "--destination", dest_dir)
          dest_dir
        end

        def run_jekyll_build(*extra_args)
          output, status = Open3.capture2e(
            { "JEKYLL_ENV" => "production" },
            RbConfig.ruby, "-S", "bundle", "exec", "jekyll", "build", *extra_args,
            chdir: ROOT
          )
          raise "Jekyll build failed:\n#{output}" unless status.success?
        end

        def read_page(site_dir, page)
          rel_path = PAGES.fetch(page) { raise ArgumentError, "Unknown page: #{page.inspect}" }
          full_path = File.join(site_dir, rel_path)
          raise "Built page not found: #{full_path}" unless File.exist?(full_path)

          Nokogiri::HTML5.parse(File.read(full_path))
        end

        def now_strip(doc)
          strip = doc.at_css("header.site-header + .now-strip")
          return nil unless strip

          {
            has_now_light: !strip.at_css(".light.light--now").nil?,
            status_word: strip.at_css(".status.status--now")&.text&.strip,
            text: strip.text.gsub(/\s+/, " ").strip
          }
        end

        def header_brand(doc)
          doc.at_css("header.site-header .brand")&.text&.gsub(/\s+/, " ")&.strip
        end

        def main_text(doc)
          doc.at_css("main")&.text&.gsub(/\s+/, " ")&.strip.to_s
        end

        def body_text(doc)
          doc.at_css("body")&.text&.gsub(/\s+/, " ")&.strip.to_s
        end

        def headline(doc)
          doc.at_css("main h1")&.text&.gsub(/\s+/, " ")&.strip
        end

        def home_intro(doc)
          doc.at_css("main .hero .lede")&.text&.gsub(/\s+/, " ")&.strip
        end

        def home_hero_label(doc)
          doc.at_css("main .hero .eyebrow")&.text&.gsub(/\s+/, " ")&.strip
        end

        def footer_tagline(doc)
          doc.at_css("footer.site-footer .footer-about p")&.text&.gsub(/\s+/, " ")&.strip
        end

        def home_now_panel(doc)
          panel = doc.at_css("main .panel .now")
          return nil unless panel

          {
            has_now_light: !panel.at_css(".light.light--now").nil?,
            status_word: panel.at_css(".status.status--now")&.text&.strip,
            heading: panel.at_css("h3")&.text&.gsub(/\s+/, " ")&.strip,
            note: panel.at_css("h3 + p")&.text&.gsub(/\s+/, " ")&.strip,
            window: panel.at_css(".now__window")&.text&.gsub(/\s+/, " ")&.strip,
            text: panel.text.gsub(/\s+/, " ").strip
          }
        end

        def route_phase(doc, id)
          item = doc.at_css("main .route [data-phase-id='#{id}']")
          return nil unless item

          {
            status_attr: item["data-status"],
            has_now_light: !item.at_css(".light.light--now").nil?,
            light_classes: item.at_css(".light")&.[]("class").to_s.split,
            status_word: item.at_css(".status")&.text&.strip,
            title: item.at_css(".route__title")&.text&.gsub(/\s+/, " ")&.strip
          }
        end

        def home_next_text(doc)
          doc.at_css("main .panel .now__next")&.text&.gsub(/\s+/, " ")&.strip
        end

        def any_phase_marked_current?(doc, id)
          !doc.at_css("[data-phase-id='#{id}'][data-status='current']").nil?
        end

        def home_doorways(doc)
          doc.css("main .doors .door").each_with_object({}) do |door, map|
            link = door.at_css("a")
            next unless link

            map[link.text.gsub(/\s+/, " ").strip] = {
              href: link["href"],
              meta: door.at_css(".door__desc, .label")&.text&.gsub(/\s+/, " ")&.strip
            }
          end
        end

        def home_roles_block(doc)
          heading = doc.at_css("main #roles-title")
          return nil unless heading

          block = heading.parent
          {
            lead: block.at_css(".roles-lead")&.text&.gsub(/\s+/, " ")&.strip,
            roles: block.css(".role").map { |el| el.text.gsub(/\s+/, " ").strip },
            later: block.at_css(".roles-later")&.text&.gsub(/\s+/, " ")&.strip
          }
        end

        def home_principles(doc)
          doc.css("main .principles .principle").map do |item|
            {
              num: item.at_css(".principle__num")&.text&.strip,
              title: item.at_css(".principle__title")&.text&.gsub(/\s+/, " ")&.strip,
              body: item.at_css(".principle__body")&.text&.gsub(/\s+/, " ")&.strip
            }
          end
        end

        def footer_social(doc)
          section = doc.at_css("footer.site-footer .footer-social")
          return nil unless section

          {
            heading: section.at_css("h2")&.text&.gsub(/\s+/, " ")&.strip,
            links: section.css("a").map do |a|
              aria = a["aria-label"]&.strip
              text = a.text.gsub(/\s+/, " ").strip
              {
                name: aria && !aria.empty? ? aria : text,
                href: a["href"],
                has_svg: !a.at_css("svg").nil?,
                aria_label: aria
              }
            end
          }
        end

        def header_nav_labels(doc)
          doc.css("header.site-header nav a").map { |a| a.text.gsub(/\s+/, " ").strip }
        end

        def footer_page_links(doc)
          doc.css("footer.site-footer nav a").each_with_object({}) do |a, map|
            map[a.text.gsub(/\s+/, " ").strip] = a["href"]
          end
        end

        def empty_state_note(doc)
          doc.at_css("main .empty")&.text&.gsub(/\s+/, " ")&.strip
        end

        def main_links(doc)
          doc.css("main a").map { |a| a["href"] }
        end

        def redirect_page_details(doc)
          {
            refresh: doc.at_css("meta[http-equiv='refresh']")&.[]("content"),
            canonical: doc.at_css("link[rel='canonical']")&.[]("href"),
            robots: doc.at_css("meta[name='robots']")&.[]("content"),
            link_href: doc.at_css("a")&.[]("href"),
            link_text: doc.at_css("a")&.text&.gsub(/\s+/, " ")&.strip,
            has_shell: !doc.at_css("header.site-header, .now-strip, footer.site-footer").nil?
          }
        end

        def about_using_section(doc)
          heading = doc.at_css("main #using-title")
          return nil unless heading

          section = heading.parent
          {
            heading: heading.text.gsub(/\s+/, " ").strip,
            items: section.css(".using li").map { |li| li.text.gsub(/\s+/, " ").strip }
          }
        end

        def about_headings(doc)
          doc.css("main h1, main h2, main h3").map { |h| h.text.gsub(/\s+/, " ").strip }
        end

        def about_body_paragraphs(doc)
          doc.css("main .about-body p").map { |p| p.text.gsub(/\s+/, " ").strip }
        end

        def about_role_chips(doc)
          doc.css("main .about-body .role").map { |el| el.text.gsub(/\s+/, " ").strip }
        end

        def about_portraits(doc)
          doc.css("main figure.portrait").map do |fig|
            img = fig.at_css("img")
            {
              src: img&.[]("src"),
              alt: img&.[]("alt"),
              width: img&.[]("width"),
              height: img&.[]("height"),
              loading: img&.[]("loading"),
              caption: fig.at_css("figcaption")&.text&.gsub(/\s+/, " ")&.strip
            }
          end
        end

        def about_source_order(doc)
          main = doc.at_css("main")
          return [] unless main

          main.css("h1, figure.portrait, .about-body p, #using-title").map do |node|
            if node.name == "h1"
              [:heading, node.text.gsub(/\s+/, " ").strip]
            elsif node.name == "figure"
              [:portrait, node.at_css("figcaption")&.text&.gsub(/\s+/, " ")&.strip]
            elsif node["id"] == "using-title"
              [:using_heading, node.text.gsub(/\s+/, " ").strip]
            else
              [:paragraph, node.text.gsub(/\s+/, " ").strip]
            end
          end
        end

        def writing_essays(doc)
          doc.css("main .essays .essay").map do |item|
            link = item.at_css("h3 a")
            {
              date: item.at_css("time")&.text&.gsub(/\s+/, " ")&.strip,
              title: link&.text&.gsub(/\s+/, " ")&.strip,
              href: link&.[]("href"),
              where: item.at_css(".essay__where")&.text&.gsub(/\s+/, " ")&.strip
            }
          end
        end

        def video_cards(doc)
          doc.css("main .videos .video[data-video-id]").map do |item|
            media_link = item.at_css("a.video__media")
            title_link = item.at_css("h2 a")
            {
              id: item["data-video-id"],
              media_href: media_link&.[]("href"),
              title: title_link&.text&.gsub(/\s+/, " ")&.strip,
              title_href: title_link&.[]("href"),
              meta: item.at_css(".video__meta")&.text&.gsub(/\s+/, " ")&.strip
            }
          end
        end

        def iframe_count(doc)
          doc.css("iframe").size
        end

        def journal_entries(doc)
          doc.css("main .log .entry").map do |entry|
            link = entry.at_css("h3 a")
            {
              date: entry.at_css("time")&.text&.gsub(/\s+/, " ")&.strip,
              title: link&.text&.gsub(/\s+/, " ")&.strip,
              href: link&.[]("href"),
              excerpt: entry.at_css(".entry__excerpt")&.text&.gsub(/\s+/, " ")&.strip
            }
          end
        end

        def journal_month_headings(doc)
          doc.css("main .log-month").map { |h| h.text.gsub(/\s+/, " ").strip }
        end

        def read_path(site_dir, url_path)
          rel = url_path.sub(%r{\A/}, "")
          rel = File.join(rel, "index.html") if rel.end_with?("/") || rel.empty?
          full_path = File.join(site_dir, rel)
          raise "Built page not found for #{url_path}: #{full_path}" unless File.exist?(full_path)

          Nokogiri::HTML5.parse(File.read(full_path))
        end

        def read_raw_file(site_dir, rel_path)
          full_path = File.join(site_dir, rel_path)
          raise "Built file not found: #{full_path}" unless File.exist?(full_path)

          File.read(full_path)
        end

        TEXT_EXTENSIONS = %w[.html .xml .css .js .svg .txt .json].freeze

        def built_text_files(site_dir)
          Dir.glob(File.join(site_dir, "**", "*")).sort.filter_map do |full_path|
            next unless File.file?(full_path)
            next unless TEXT_EXTENSIONS.include?(File.extname(full_path).downcase)

            {
              path: full_path.delete_prefix("#{site_dir}/"),
              raw: File.read(full_path)
            }
          end
        end

        def built_pages_feed_and_sitemap(site_dir)
          html_files = Dir.glob(File.join(site_dir, "**", "*.html")).sort
          xml_files = %w[feed.xml sitemap.xml].map { |f| File.join(site_dir, f) }
          (html_files + xml_files).map do |full_path|
            raise "Built file not found: #{full_path}" unless File.exist?(full_path)

            {
              path: full_path.delete_prefix("#{site_dir}/"),
              raw: File.read(full_path)
            }
          end
        end

        def built_html_pages(site_dir)
          Dir.glob(File.join(site_dir, "**", "*.html")).sort.map do |full_path|
            rel_path = full_path.delete_prefix("#{site_dir}/")
            doc = Nokogiri::HTML5.parse(File.read(full_path))
            attr_values = doc.css("*").flat_map { |el| el.attribute_nodes.map(&:value) }
            {
              path: rel_path,
              text: doc.text.gsub(/\s+/, " ").tr("\u2019", "'").strip,
              attributes: attr_values.join(" ").gsub(/\s+/, " ").tr("\u2019", "'").strip
            }
          end
        end

        def external_resource_urls(site_dir)
          urls = []
          Dir.glob(File.join(site_dir, "**", "*.html")).sort.each do |full_path|
            rel_path = full_path.delete_prefix("#{site_dir}/")
            doc = Nokogiri::HTML5.parse(File.read(full_path))
            doc.css("link[rel='stylesheet'], link[rel='preload'], link[rel='preconnect'], script[src], img[src], iframe[src], source[src]").each do |node|
              url = node["href"] || node["src"]
              next unless url && url.match?(%r{\Ahttps?://}i)

              urls << [rel_path, url]
            end
          end
          css = read_raw_file(site_dir, "assets/css/main.css")
          css.scan(/url\(\s*['"]?(https?:\/\/[^'")\s]+)['"]?\s*\)/i).flatten.each do |url|
            urls << ["assets/css/main.css", url]
          end
          urls
        end

        def built_scripts(site_dir)
          Dir.glob(File.join(site_dir, "assets", "js", "**", "*.js")).sort.map do |full_path|
            {
              path: full_path.delete_prefix("#{site_dir}/"),
              bytes: File.size(full_path)
            }
          end
        end

        def png_dimensions(site_dir, rel_path)
          full_path = File.join(site_dir, rel_path)
          raise "Built PNG not found: #{full_path}" unless File.exist?(full_path)

          header = File.binread(full_path, 24)
          raise "Invalid PNG header in #{rel_path}" unless header.start_with?("\x89PNG\r\n\x1A\n".b)

          header.byteslice(16, 8).unpack("NN")
        end

        def check_html_proofer(site_dir)
          HTMLProofer.check_directory(
            site_dir,
            disable_external: true,
            checks: %w[Links Images Scripts],
            ignore_empty_alt: true,
            log_level: :error
          ).run
        end

        def feed_entries(site_dir)
          xml = Nokogiri::XML(read_raw_file(site_dir, "feed.xml"))
          xml.remove_namespaces!
          xml.xpath("//entry").map do |entry|
            {
              title: entry.at_xpath("title")&.text&.strip,
              href: entry.at_xpath("link[@rel='alternate']")&.[]("href")
            }
          end
        end

        def sitemap_urls(site_dir)
          xml = Nokogiri::XML(read_raw_file(site_dir, "sitemap.xml"))
          xml.remove_namespaces!
          xml.xpath("//url/loc").map { |loc| loc.text.strip }
        end

        def post_details(doc)
          article = doc.at_css("main article")
          return nil unless article

          crumb = article.at_css(".post-head .crumb")
          share = article.at_css(".post-foot .share")
          prev_link = article.at_css(".pager a[rel='prev']")
          next_link = article.at_css(".pager a[rel='next']")
          lead_img = article.at_css(".post-lead img")

          {
            title: article.at_css(".post-head h1")&.text&.gsub(/\s+/, " ")&.strip,
            date: article.at_css(".post-meta time")&.text&.gsub(/\s+/, " ")&.strip,
            crumb_text: crumb&.text&.gsub(/\s+/, " ")&.strip,
            crumb_href: crumb&.[]("href"),
            lead_image_src: lead_img&.[]("src"),
            body: article.at_css(".prose")&.text&.gsub(/\s+/, " ")&.strip.to_s,
            share_text: share&.text&.gsub(/\s+/, " ")&.strip,
            share_href: share&.[]("href"),
            share_has_svg: !share&.at_css("svg").nil?,
            prev_href: prev_link&.[]("href"),
            next_href: next_link&.[]("href"),
            pager_text: article.at_css(".pager")&.text&.gsub(/\s+/, " ")&.strip.to_s
          }
        end

        def path_groups(doc)
          doc.css("main .journey-group").map do |group|
            {
              heading: group.at_css("h2")&.text&.gsub(/\s+/, " ")&.strip,
              phase_ids: group.css(".phase[data-phase-id]").map { |li| li["data-phase-id"].to_i }
            }
          end
        end

        def path_phases(doc)
          doc.css("main .phase[data-phase-id]").map do |item|
            {
              id: item["data-phase-id"].to_i,
              status_attr: item["data-status"],
              light_classes: item.at_css(".light")&.[]("class").to_s.split,
              status_word: item.at_css(".phase__meta .status")&.text&.strip,
              date: item.at_css(".phase__window")&.text&.gsub(/\s+/, " ")&.strip,
              title: item.at_css(".phase__body h3")&.text&.gsub(/\s+/, " ")&.strip,
              summary: item.at_css(".phase__body p")&.text&.gsub(/\s+/, " ")&.strip,
              full_text: item.text.gsub(/\s+/, " ").strip,
              goals: item.css(".goal").map do |g|
                {
                  label: g.at_css(".goal__k")&.text&.strip,
                  text: g.text.gsub(/\s+/, " ").strip
                }
              end
            }
          end
        end
      end
    end
  end
end
