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
      end
    end
  end
end
