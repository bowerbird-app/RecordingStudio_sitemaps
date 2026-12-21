# frozen_string_literal: true

module RecordingStudioSitemaps
  module Api
    # Admin root only, then AdminRoot :view. Same gate as Rebuild.
    module Guard
      module_function

      def authorize!(context)
        deny_foreign_root!(context)
        deny_without_view!(context)
      end

      def deny_foreign_root!(context)
        admin_root = Access.admin_root_recording
        root = context.root_recording
        return if admin_root.present? && root.present? && admin_root.id == root.id

        raise RecordingStudioApi::NotFoundError, "Root was not found"
      end

      def deny_without_view!(context)
        return if Access.can_view?(context)

        raise RecordingStudioApi::AuthorizationError,
              "API access grant is not authorized for this capability"
      end
    end
  end
end
