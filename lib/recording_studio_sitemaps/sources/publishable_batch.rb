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
        scope = recording_model.where(parent_recording_id: parent_ids, recordable_type: CHILD_TYPE)
        scope = kept(scope) if trashed_column?(recording_model)
        scope.respond_to?(:includes) ? scope.includes(:recordable) : scope
      end

      def kept_recordings(model, type_name, ids)
        scope = model.where(recordable_type: type_name, recordable_id: ids)
        scope = kept(scope) if trashed_column?(model)
        scope.order(:created_at, :id)
      end

      def kept(scope)
        scope.where(trashed_at: nil)
      end

      def recording_model
        return unless defined?(RecordingStudio::Recording)

        model = RecordingStudio::Recording
        model if model.respond_to?(:where)
      end

      def trashed_column?(model)
        model.respond_to?(:column_names) && model.column_names.include?("trashed_at")
      end
    end
  end
end
