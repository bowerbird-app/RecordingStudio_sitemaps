# frozen_string_literal: true

module RecordingStudioSitemaps
  module Sources
    # Default source. Hosts that only use Publishable keep the old sitemap
    # with no setup. A host or gem can unregister :publishable and replace it.
    #
    # This asks each recordable type for `.indexable` and walks it in batches.
    # Which rows that scope returns is Publishable's decision.
    class Publishable
      include PublishableBatch
      include PublishableEvent

      NAME = :publishable
      BATCH_SIZE = 500

      def self.entry_for_event(event)
        new(nil).entry_for_event(event)
      end

      def self.stale_locs_for_event(event, keep:)
        new(nil).stale_locs_for_event(event, keep: keep)
      end

      def self.indexable_event?(event)
        new(nil).indexable_event?(event)
      end

      def initialize(batch)
        @batch = batch
      end

      def call
        indexable_types.each { |type| yield_type(type) }
        nil
      end

      private

      def yield_type(type)
        each_recordable_batch(type.indexable) do |recordables|
          entries = entries_for(type, recordables)
          @batch.yield(entries) if entries.any?
        end
      end

      def entries_for(type, recordables)
        recordings = recordings_for(type, recordables)
        children = children_for(recordings.values)
        recordables.filter_map do |recordable|
          recording = recordings[recordable.id]
          entry_for(recordable, recording, children[recording.try(:id)])
        end
      end

      def entry_for(recordable, recording, child_recording)
        loc = loc_for(recordable, child_recording)
        return if loc.blank?

        Entry.new(
          loc: loc,
          lastmod: lastmod_for(recordable, child_recording),
          title: title_for(recordable),
          type: type_label(recordable),
          recording: recording
        )
      end

      def loc_for(recordable, child_recording)
        loc_from_child(recordable, child_recording, child_recording.try(:recordable)) ||
          AbsoluteUrl.call(recordable.try(:indexable_url))
      end

      def loc_from_child(recordable, child_recording, publishable)
        raw = publishable.try(:canonical_url).presence
        raw ||= routed_path(child_recording, publishable, recordable)
        AbsoluteUrl.call(raw)
      end

      def lastmod_for(recordable, child_recording)
        child_recording.try(:recordable).try(:publish_at) ||
          recordable.try(:current_publishable_for_index).try(:publish_at)
      end

      def each_recordable_batch(relation)
        unless relation.respond_to?(:in_batches)
          yield array_of(relation)
          return
        end

        relation.in_batches(of: BATCH_SIZE) do |batch|
          rows = array_of(batch)
          yield rows if rows.any?
        end
      end

      def array_of(relation)
        relation.respond_to?(:to_a) ? relation.to_a : Array(relation)
      end

      def indexable_types
        return [] unless defined?(RecordingStudio)

        Array(RecordingStudio.configuration.recordable_types).filter_map do |type_name|
          type = type_name.to_s.safe_constantize
          type if type.respond_to?(:indexable)
        end
      end

      def title_for(recordable)
        recordable.try(:title).presence ||
          recordable.try(:name).presence ||
          type_label(recordable)
      end

      def type_label(recordable)
        return unless defined?(RecordingStudio)
        return unless RecordingStudio.respond_to?(:recordable_type_label)

        RecordingStudio.recordable_type_label(recordable)
      end

      def routed_path(child_recording, publishable, recordable)
        return if child_recording.blank? || !defined?(RecordingStudioPublishable::Routing)

        RecordingStudioPublishable::Routing.path_for(
          publishable_recording: child_recording,
          publishable: publishable,
          parent_recordable_type: recordable&.class&.name
        )
      end
    end
  end
end
