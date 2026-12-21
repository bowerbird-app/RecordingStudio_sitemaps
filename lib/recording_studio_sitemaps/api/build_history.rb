# frozen_string_literal: true

module RecordingStudioSitemaps
  module Api
    class BuildHistory
      DEFAULT_LIMIT = 25
      MAX_LIMIT = 100

      def self.call(context)
        new(context).call
      end

      def initialize(context)
        @context = context
      end

      def call
        Guard.authorize!(context)

        relation = filtered_logs
        limit, offset = Params.page(context, default: DEFAULT_LIMIT, max: MAX_LIMIT)
        {
          items: relation.offset(offset).limit(limit).map { |log| serialize(log) },
          total: relation.count
        }
      end

      private

      attr_reader :context

      def filtered_logs
        relation = GenerationLog.newest_first
        from = Params.time(context, :from)
        to = Params.time(context, :to)
        relation = relation.where(built_at: from..) if from
        relation = relation.where(built_at: ..to) if to
        relation
      end

      def serialize(log)
        {
          id: log.id,
          built_at: log.built_at,
          status: log.status,
          url_count: log.url_count,
          source: log.source,
          error_message: log.error_message
        }
      end
    end
  end
end
