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

        loc = loc_from_child(parent_recording_for(event)&.recordable, child_from_event(event), previous)
        loc.present? && loc != keep ? [loc] : []
      end

      def indexable_event?(event)
        recordable = parent_recording_for(event)&.recordable
        type = recordable&.class
        return false unless type.respond_to?(:indexable)

        type.indexable.where(id: recordable.id).exists?
      end

      private

      def parent_recording_for(event)
        event.try(:recording).try(:parent_recording)
      end

      def child_from_event(event)
        event.try(:recording)
      end
    end
  end
end
