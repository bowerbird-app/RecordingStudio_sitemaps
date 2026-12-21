# frozen_string_literal: true

module RecordingStudioSitemaps
  module Api
    class Coverage
      def self.call(context)
        new(context).call
      end

      def initialize(context)
        @context = context
      end

      def call
        Guard.authorize!(context)

        snapshot = RecordingStudioSitemaps::Coverage.snapshot
        {
          included: snapshot.included,
          offered: snapshot.offered,
          types: snapshot.types.map { |type| serialize_type(type) }
        }
      end

      private

      attr_reader :context

      def serialize_type(type)
        {
          label: type.label,
          included: type.included,
          offered: type.offered
        }
      end
    end
  end
end
