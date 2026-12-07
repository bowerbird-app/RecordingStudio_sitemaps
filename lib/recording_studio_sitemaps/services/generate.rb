# frozen_string_literal: true

module RecordingStudioSitemaps
  module Services
    class Generate
      def self.call(source: :system)
        new(source: source).call
      end

      def initialize(source:)
        @source = source.to_s
      end

      def call
        count, xml = build_xml
        GenerationWriter.success(source: @source, url_count: count, xml: xml)
      rescue StandardError => e
        GenerationWriter.error(source: @source, error: e)
      end

      private

      def build_xml
        count = 0
        xml = XmlBuilder.stream do |document|
          Collection.each_decision do |decision|
            next unless decision.accepted?

            document.add(decision.entry)
            count += 1
          end
        end
        [count, xml]
      end
    end
  end
end
