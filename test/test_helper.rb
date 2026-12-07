# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)

require_relative "simplecov_helper"
require "minitest/autorun"
require "rails"
require "active_support/time"
Time.zone ||= "UTC"
require "recording_studio_sitemaps"
require "i18n"

# Gem suite does not boot a Rails app, so the engine never appends its
# config/locales. Load English into the backend without mutating
# I18n.load_path (wave-2 locale-loading rule).
I18n.backend.load_translations(File.expand_path("../config/locales/en.yml", __dir__))

module SitemapRegistryIsolation
  def run(*)
    sources = RecordingStudioSitemaps.sources.snapshot
    filters = RecordingStudioSitemaps.filters.snapshot
    super
  ensure
    RecordingStudioSitemaps.sources.restore(sources) if sources
    RecordingStudioSitemaps.filters.restore(filters) if filters
  end
end

Minitest::Test.prepend(SitemapRegistryIsolation)

unless RecordingStudioSitemaps.const_defined?(:GenerationLog, false)
  generation_log = Class.new do
    def self.latest
      nil
    end

    def self.latest_successful
      nil
    end

    def self.create!(**)
      nil
    end

    def self.order(*)
      []
    end

    def self.transaction
      yield
    end
  end
  generation_log.const_set(:SUCCESS, "success")
  generation_log.const_set(:ERROR, "error")
  RecordingStudioSitemaps.const_set(:GenerationLog, generation_log)
end
