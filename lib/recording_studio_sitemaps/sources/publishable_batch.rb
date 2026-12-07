# frozen_string_literal: true

module RecordingStudioSitemaps
  module Sources
    module PublishableBatch
      CHILD_TYPE = "RecordingStudioPublishable::Publishable"

      private

      def recordings_for(type, recordables)
        model = recording_model
        return {} if model.nil? || type.name.blank? || recordables.empty?

        kept_recordings(model, type.name, recordables.map(&:id)).each_with_object({}) do |recording, map|
          map[recording.recordable_id] = recording
        end
      end

      def children_for(recordings)
        rows = Array(recordings).compact
        return {} unless child_query_ready?(rows)

        child_scope(rows.map(&:id)).order(:id).each_with_object({}) do |child, map|
          map[child.parent_recording_id] ||= child
        end
      end

      def child_query_ready?(rows)
        model = recording_model
        model.present? && rows.any? && defined?(ActiveRecord::Base) && rows.first.is_a?(ActiveRecord::Base)
      end

      def child_scope(parent_ids)
        scope = kept_scope(recording_model).where(parent_recording_id: parent_ids, recordable_type: CHILD_TYPE)
        scope.respond_to?(:includes) ? scope.includes(:recordable) : scope
      end

      def kept_recordings(model, type_name, ids)
        kept_scope(model).where(recordable_type: type_name, recordable_id: ids).order(:created_at, :id)
      end

      def kept_scope(model)
        model.respond_to?(:kept) ? model.kept : model
      end

      def recording_model
        return unless defined?(RecordingStudio::Recording)

        model = RecordingStudio::Recording
        model if model.respond_to?(:where)
      end
    end
  end
end
