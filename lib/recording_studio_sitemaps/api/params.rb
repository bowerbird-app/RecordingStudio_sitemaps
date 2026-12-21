# frozen_string_literal: true

module RecordingStudioSitemaps
  module Api
    module Params
      module_function

      def read(context, key)
        params = context.params || {}
        params[key] || params[key.to_s]
      end

      def page(context, default:, max:)
        limit = integer(read(context, :limit), default)
        offset = integer(read(context, :offset), 0)
        raise_invalid!("limit must be at least 1") if limit < 1
        raise_invalid!("offset must be 0 or more") if offset.negative?

        [[limit, max].min, offset]
      end

      def time(context, key)
        value = read(context, key)
        return if value.blank?

        parsed = Time.zone.parse(value.to_s)
        raise_invalid!("#{key} must be a date or time") if parsed.nil?

        parsed
      rescue ArgumentError, TypeError
        raise_invalid!("#{key} must be a date or time")
      end

      def integer(value, default)
        return default if value.blank?

        Integer(value)
      rescue ArgumentError, TypeError
        raise_invalid!("#{value.inspect} is not a whole number")
      end

      def raise_invalid!(message)
        raise RecordingStudioApi::InvalidActionInputError, message
      end
    end
  end
end
