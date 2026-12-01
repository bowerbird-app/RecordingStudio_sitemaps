# frozen_string_literal: true

module RecordingStudioSitemaps
  module Admin
    class << self
      def coverage_widget
        @coverage_widget ||= RecordingStudioAdmin::Widget.new(WIDGET_COVERAGE) do
          type :progress
          title "Coverage"
          info { |_| RecordingStudioSitemaps::Admin.coverage_info }
          hide_change
          hide_period
          metadata { |_| RecordingStudioSitemaps::Admin.coverage_metadata }
        end
      end

      def findable_widget
        @findable_widget ||= RecordingStudioAdmin::Widget.new(WIDGET_FINDABLE) do
          type :list
          title "In the sitemap"
          info "Pages search engines can pick up from this sitemap."
          list_options({ divider: true })
          items { |_| RecordingStudioSitemaps::Admin.findable_items }
        end
      end

      def missing_widget
        @missing_widget ||= RecordingStudioAdmin::Widget.new(WIDGET_MISSING) do
          type :list
          title "Missing"
          info "Left out by a filter, and why."
          list_options({ divider: true })
          items { |_| RecordingStudioSitemaps::Admin.missing_items }
        end
      end

      def index_size_widget
        @index_size_widget ||= RecordingStudioAdmin::Widget.new(
          WIDGET_INDEX_SIZE,
          blast_radius: :site,
          &INDEX_SIZE_WIDGET
        )
      end

      def last_build_widget
        @last_build_widget ||= RecordingStudioAdmin::Widget.new(
          WIDGET_LAST_BUILD,
          blast_radius: :site,
          &LAST_BUILD_WIDGET
        )
      end
    end

    INDEX_SIZE_WIDGET = proc do
      type :chart
      title "Index size"
      info "How many pages made the sitemap each rebuild."
      hide_metric
      hide_change
      hide_period
      chart_type :area
      chart_options do |context|
        range = context.widget_time_range(default_preset_key: :last_30_days)
        RecordingStudioSitemaps::Admin.index_size_chart_options(
          height: 160,
          range: range,
          xaxis: { labels: { show: false } }
        )
      end
      series do |context|
        range = context.widget_time_range(default_preset_key: :last_30_days)
        RecordingStudioSitemaps::Admin.index_size_series(format_x: false, range: range)
      end
      link_label "Build history"
      link_to { |context| context.admin_screen_path("build_history") }
    end

    LAST_BUILD_WIDGET = proc do
      type :number
      title "Last build"
      info "How long since the newest sitemap write."
      hide_change
      hide_period
      value { |context| RecordingStudioSitemaps::Admin.last_build_value(context) }
      metadata { |context| RecordingStudioSitemaps::Admin.last_build_metadata(context) }
      link_label "Build history"
      link_to { |context| context.admin_screen_path("build_history") }
    end
  end
end
