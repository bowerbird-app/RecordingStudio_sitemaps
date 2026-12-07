# frozen_string_literal: true

require "test_helper"

class PatchTest < Minitest::Test
  Event = Struct.new(:recordable_type, :recording, :recordable, :previous_recordable, keyword_init: true)

  def setup
    super
    @created = nil
    @xml = RecordingStudioSitemaps::XmlBuilder.build(
      [
        { loc: "https://example.test/keep", lastmod: Time.utc(2026, 8, 1) },
        { loc: "https://example.test/gone", lastmod: Time.utc(2026, 8, 1) }
      ]
    )
  end

  def test_accepted_entry_is_upserted_without_rebuild
    event = Event.new(recordable_type: "RecordingStudioPublishable::Publishable")
    entry = RecordingStudioSitemaps::Entry.new(loc: "https://example.test/new")
    rebuilt = false

    RecordingStudioSitemaps.stub(:rebuild!, ->(*) { rebuilt = true }) do
      stub_patch(event, entry: entry, keep: true, xml: @xml) do
        RecordingStudioSitemaps::Services::Patch.call(event: event)
      end
    end

    refute rebuilt
    assert_equal "success", @created[:status]
    assert_equal "publish", @created[:source]
    assert_includes @created[:xml], "https://example.test/new"
    assert_includes @created[:xml], "https://example.test/keep"
    assert_includes @created[:xml], "https://example.test/gone"
    assert_equal 3, @created[:url_count]
  end

  def test_unpublished_entry_is_removed
    event = Event.new(recordable_type: "RecordingStudioPublishable::Publishable")
    entry = RecordingStudioSitemaps::Entry.new(loc: "https://example.test/gone")

    stub_patch(event, entry: entry, keep: false, xml: @xml) do
      RecordingStudioSitemaps::Services::Patch.call(event: event)
    end

    assert_equal "success", @created[:status]
    assert_equal 1, @created[:url_count]
    refute_includes @created[:xml], "https://example.test/gone"
    assert_includes @created[:xml], "https://example.test/keep"
  end

  def test_a_patch_error_writes_a_failed_log
    event = Event.new(recordable_type: "RecordingStudioPublishable::Publishable")
    logs = []

    logger = Object.new
    logger.define_singleton_method(:error) { |message| logs << message }
    RecordingStudioSitemaps::GenerationLog.stub(:transaction, ->(*) { raise "boom" }) do
      RecordingStudioSitemaps::GenerationLog.stub(:create!, ->(**attrs) { @created = attrs }) do
        Rails.stub(:logger, logger) do
          RecordingStudioSitemaps::Services::Patch.call(event: event)
        end
      end
    end

    assert_equal "error", @created[:status]
    assert_equal "Failed", @created[:error_message]
    assert_equal "publish", @created[:source]
    assert(logs.any? { |message| message.include?("boom") })
  end

  private

  def stub_patch(_event, entry:, keep:, xml:, &block)
    log = Struct.new(:xml).new(xml)
    RecordingStudioSitemaps::GenerationLog.stub(:latest_successful, log) do
      RecordingStudioSitemaps::GenerationLog.stub(:create!, ->(**attrs) { @created = attrs }) do
        RecordingStudioSitemaps::Sources::Publishable.stub(:entry_for_event, ->(*) { entry }) do
          RecordingStudioSitemaps::Sources::Publishable.stub(:stale_locs_for_event, ->(*) { [] }) do
            RecordingStudioSitemaps::Sources::Publishable.stub(:indexable_event?, ->(*) { keep }) do
              RecordingStudioSitemaps.configuration.stub(:public_base_url, "https://example.test", &block)
            end
          end
        end
      end
    end
  end
end
