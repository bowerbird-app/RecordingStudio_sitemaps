# frozen_string_literal: true

module RecordingStudioSitemaps
  module Api
    class Exclusions
      DEFAULT_LIMIT = 100
      MAX_LIMIT = 500

      def self.call(context)
        new(context).call
      end

      def initialize(context)
        @context = context
      end

      def call
        Guard.authorize!(context)

        items = RecordingStudioSitemaps::Exclusions.items
        limit, offset = Params.page(context, default: DEFAULT_LIMIT, max: MAX_LIMIT)
        {
          items: items.drop(offset).first(limit).map { |item| serialize(item) },
          total: items.size
        }
      end

      private

      attr_reader :context

      def serialize(item)
        {
          title: item.title,
          loc: item.loc,
          filter_name: item.filter_name.to_s,
          reason: item.reason,
          detail: item.detail
        }
      end
    end
  end
end
