# frozen_string_literal: true

module RecordingStudioSitemaps
  module Services
    # Adds, updates, or removes one loc on the last successful urlset.
    class Patch
      SOURCE = :publish

      def self.call(event:)
        new(event: event).call
      end

      def initialize(event:)
        @event = event
      end

      def call
        GenerationLog.transaction { apply }
      rescue StandardError => e
        GenerationWriter.error(source: SOURCE, error: e)
      end

      private

      def apply
        urlset = StoredUrlset.new(locked_xml)
        write_entry(urlset)
        GenerationWriter.success(source: SOURCE, url_count: urlset.url_count, xml: urlset.to_s)
      end

      def write_entry(urlset)
        stale = Sources::Publishable.stale_locs_for_event(@event, keep: offered&.loc)
        return urlset.upsert(offered, also_remove: stale) if keep?

        urlset.remove(offered&.loc)
        stale.each { |loc| urlset.remove(loc) }
      end

      def keep?
        return false unless Sources::Publishable.indexable_event?(@event)
        return false if offered.blank?

        Collection.decision_for(offered).accepted?
      end

      def offered
        @offered ||= Sources::Publishable.entry_for_event(@event)
      end

      def locked_xml
        latest_log&.xml
      end

      def latest_log
        return GenerationLog.successful.lock.newest_first.first if GenerationLog.respond_to?(:lock)

        GenerationLog.latest_successful
      end
    end
  end
end
