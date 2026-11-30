# frozen_string_literal: true

module RecordingStudioSitemaps
  module Admin
    # Newest sitemap write as a whole number plus a unit. The number is the
    # widget value. The unit is metadata[:unit_label] (a tooltip) and the
    # section subtitle.
    module LastBuild
      AGE = "sitemaps.last_build_age"
      EMPTY = "No sitemap"
      MINUTE = 60
      HOUR = 60 * MINUTE
      DAY = 24 * HOUR

      module_function

      def value(context = nil)
        count, = reading(context)
        count.nil? ? EMPTY : count
      end

      def metadata(context = nil)
        _, unit = reading(context)
        unit ? { unit_label: unit } : {}
      end

      def ago(seconds)
        count, unit = parts(seconds)
        "#{count} #{unit} ago"
      end

      def metric(context)
        RecordingStudioMetrics::Admin.execute(
          AGE,
          admin_context: context || system_context,
          scope: :site,
          site_authorized: true,
          cache: false
        )
      end

      def system_context
        RecordingStudioMetrics::Context.new(scope: :site, system: true, site_authorized: true, timezone: "UTC")
      end

      def reading(context)
        seconds = metric(context)&.value
        return [nil, nil] if seconds.nil?

        parts(seconds)
      end
      private_class_method :reading

      def parts(seconds)
        whole = [seconds.to_f.floor, 0].max
        count, name = bucket(whole)
        [count, unit_name(name, count)]
      end
      private_class_method :parts

      def bucket(whole)
        return [whole / MINUTE, "minute"] if whole < HOUR
        return [whole / HOUR, "hour"] if whole < DAY

        [whole / DAY, "day"]
      end
      private_class_method :bucket

      def unit_name(name, count)
        return name if count == 1

        "#{name}s"
      end
      private_class_method :unit_name
    end
  end
end
