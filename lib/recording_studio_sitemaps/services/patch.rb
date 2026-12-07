# frozen_string_literal: true

module RecordingStudioSitemaps
  module Services
    class Patch
      SOURCE = :publish
      LOCK_KEY = 1_381_192_528

      def self.call(event:)
        new(event: event).call
      end

      def initialize(event:)
        @event = event
      end

      def call
        GenerationLog.transaction(requires_new: true) { apply }
      rescue StandardError => e
        write_error(e)
      end

      private

      def apply
        lock_patch!
        xml = GenerationLog.latest_successful&.xml
        unless StoredUrlset.patchable?(xml)
          RecordingStudioSitemaps.rebuild!(source: SOURCE)
          return
        end

        urlset = StoredUrlset.new(xml)
        write_entry(urlset)
        GenerationWriter.success(source: SOURCE, url_count: urlset.url_count, xml: urlset.to_s)
      end

      def write_entry(urlset)
        keep_loc = offered&.loc
        stale = Sources::Publishable.stale_locs_for_event(@event, keep: keep_loc)
        if keep?
          urlset.upsert(offered, also_remove: stale)
        else
          urlset.remove(keep_loc)
          stale.each { |loc| urlset.remove(loc) }
        end
      end

      def keep?
        return false unless Sources::Publishable.indexable_event?(@event)
        return false if offered.blank?

        Collection.new.decide(offered).accepted?
      end

      def offered
        @offered ||= Sources::Publishable.entry_for_event(@event)
      end

      def lock_patch!
        GenerationLog.connection.execute("SELECT pg_advisory_xact_lock(#{LOCK_KEY})")
      end

      def write_error(error)
        GenerationWriter.error(source: SOURCE, error: error)
      rescue StandardError
        GenerationWriter.log_error(error)
      end
    end
  end
end
