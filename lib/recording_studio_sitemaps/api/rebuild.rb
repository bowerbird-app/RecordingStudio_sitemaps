# frozen_string_literal: true

module RecordingStudioSitemaps
  module Api
    class Rebuild
      def self.call(context)
        new(context).call
      end

      def initialize(context)
        @context = context
      end

      def call
        Guard.authorize!(context)

        log = RecordingStudioSitemaps.rebuild!(source: :api)
        {
          id: log.id,
          status: log.status,
          url_count: log.url_count,
          built_at: log.built_at,
          source: log.source
        }
      end

      private

      attr_reader :context
    end
  end
end
