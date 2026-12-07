# frozen_string_literal: true

require "test_helper"

class PatchTest < Minitest::Test
  Event = Struct.new(:recordable_type, :recording, :recordable, :previous_recordable, keyword_init: true)

  def test_a_patch_error_writes_a_failed_log
    event = Event.new(recordable_type: "RecordingStudioPublishable::Publishable")
    created = nil
    logs = []
    logger = Object.new
    logger.define_singleton_method(:error) { |message| logs << message }

    RecordingStudioSitemaps::GenerationLog.stub(:transaction, ->(*_args, **_kwargs) { raise "boom" }) do
      RecordingStudioSitemaps::GenerationLog.stub(:create!, ->(**attrs) { created = attrs }) do
        Rails.stub(:logger, logger) do
          RecordingStudioSitemaps::Services::Patch.call(event: event)
        end
      end
    end

    assert_equal "error", created[:status]
    assert_equal "Failed", created[:error_message]
    assert_equal "publish", created[:source]
    assert(logs.any? { |message| message.include?("boom") })
  end
end
