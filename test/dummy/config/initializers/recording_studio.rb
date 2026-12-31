# frozen_string_literal: true

RecordingStudio.configure do |config|
  config.recordable_types = [
    "Workspace",
    "Folder",
    "Page",
    "AdminRoot",
    "AdminHomeWidget",
    "RecordingStudioPublishable::Publishable"
  ]

  config.require_recordable_declarations = true

  # Core 7 denies a write until this callback allows it.
  config.authorize_write = ->(**) { true }

  config.app_name = "Dummy host" if config.respond_to?(:app_name=)

  config.actor = -> { Current.actor }

  config.event_notifications_enabled = true

  config.idempotency_mode = :return_existing

  config.recordable_dup_strategy = :dup
end
