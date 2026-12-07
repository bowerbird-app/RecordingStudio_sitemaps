# frozen_string_literal: true

module RecordingStudioSitemaps
  module Sources
    module PublishableEvent
      def entry_for_event(event)
        parent = parent_recording_for(event)
        recordable = parent&.recordable
        return if recordable.blank?

        entry_for(recordable, parent, child_from_event(event))
      end

      def stale_locs_for_event(event, keep:)
        previous = event.try(:previous_recordable)
        return [] if previous.blank?

        loc = loc_for(previous)
        loc ||= previous_loc(event, previous)
        loc.present? && loc != keep ? [loc] : []
      end

      def indexable_event?(event)
        recordable = parent_recording_for(event)&.recordable
        type = recordable&.class
        return false unless type.respond_to?(:indexable)

        type.indexable.where(id: recordable.id).exists?
      end

      private

      def previous_loc(event, previous)
        AbsoluteUrl.call(
          public_url_for(
            child_from_event(event),
            previous,
            parent_recording_for(event)&.recordable
          )
        )
      end

      def public_url_for(child_recording, publishable, recordable)
        return if child_recording.blank? || publishable.blank?
        return unless defined?(RecordingStudioPublishable::Routing)
        return unless RecordingStudioPublishable::Routing.respond_to?(:url_for)

        RecordingStudioPublishable::Routing.url_for(
          publishable_recording: child_recording,
          publishable: publishable,
          parent_recordable_type: recordable&.class&.name
        )
      end

      def parent_recording_for(event)
        event.try(:recording).try(:parent_recording)
      end

      def child_from_event(event)
        event.try(:recording)
      end
    end
  end
end
