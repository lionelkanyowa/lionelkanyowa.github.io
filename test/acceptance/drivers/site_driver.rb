# frozen_string_literal: true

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

      @built_sites = {}

      class << self
        def build(variant = :real_data)
          return @built_sites[variant] if @built_sites.key?(variant)

          case variant
          when :real_data
            output, status = Open3.capture2e(
              { "JEKYLL_ENV" => "production" },
              RbConfig.ruby, "-S", "bundle", "exec", "jekyll", "build",
              chdir: ROOT
            )
            raise "Jekyll build failed:\n#{output}" unless status.success?

            @built_sites[variant] = File.join(ROOT, "_site")
          else
            raise ArgumentError, "Unknown site variant: #{variant.inspect}"
          end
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

        def headline(doc)
          doc.at_css("main h1")&.text&.gsub(/\s+/, " ")&.strip
        end

        def home_now_panel(doc)
          panel = doc.at_css("main .panel .now")
          return nil unless panel

          {
            has_now_light: !panel.at_css(".light.light--now").nil?,
            status_word: panel.at_css(".status.status--now")&.text&.strip,
            heading: panel.at_css("h3")&.text&.gsub(/\s+/, " ")&.strip,
            text: panel.text.gsub(/\s+/, " ").strip
          }
        end

        def route_phase(doc, id)
          item = doc.at_css("main .route [data-phase-id='#{id}']")
          return nil unless item

          {
            status_attr: item["data-status"],
            has_now_light: !item.at_css(".light.light--now").nil?,
            status_word: item.at_css(".status")&.text&.strip,
            title: item.at_css(".route__title")&.text&.gsub(/\s+/, " ")&.strip
          }
        end

        def home_doorways(doc)
          doc.css("main .doors .door").each_with_object({}) do |door, map|
            link = door.at_css("a")
            next unless link

            map[link.text.gsub(/\s+/, " ").strip] = {
              href: link["href"],
              meta: door.at_css(".label")&.text&.gsub(/\s+/, " ")&.strip
            }
          end
        end
      end
    end
  end
end
