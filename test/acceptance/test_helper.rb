# frozen_string_literal: true

require "bundler/setup"
require "minitest/autorun"
require "acceptance/dsl"

class AcceptanceTest < Minitest::Test
  include Acceptance::DSL
end
