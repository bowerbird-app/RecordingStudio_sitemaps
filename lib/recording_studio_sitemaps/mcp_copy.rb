# frozen_string_literal: true

module RecordingStudioSitemaps
  # Named MCP tools when Recording Studio MCP is loaded.
  # This gem does not depend on it. Hosts that skip MCP keep the Admin UI and API only.
  module McpCopy
    API = :operations
    ENDPOINT_TOOLS = [
      {
        name: "sitemaps.rebuild",
        title: "Rebuild sitemap",
        description: "Writes a new public sitemap. Same action as Admin Rebuild. Needs view on Admin.",
        input: {},
        output: "The new generation log: id, status, url_count, built_at, and source."
      },
      {
        name: "sitemaps.exclusions",
        title: "List sitemap exclusions",
        description: "URLs a filter or built-in check left out of the sitemap. " \
                     "Optional limit and offset. Needs view on Admin.",
        input: {
          "limit" => { description: "Page size. Default 100, max 500." },
          "offset" => { description: "Rows to skip. Default 0." }
        },
        output: "Withheld entries with title, loc, filter_name, reason, and detail, plus total."
      },
      {
        name: "sitemaps.build_history",
        title: "List sitemap build history",
        description: "Generation logs, newest first. Optional from, to, limit, and offset. " \
                     "Does not include sitemap XML. Needs view on Admin.",
        input: {
          "from" => { description: "Inclusive start of built_at. ISO-8601." },
          "to" => { description: "Inclusive end of built_at. ISO-8601." },
          "limit" => { description: "Page size. Default 25, max 100." },
          "offset" => { description: "Rows to skip. Default 0." }
        },
        output: "Logs with id, built_at, status, url_count, source, and error_message, plus total."
      },
      {
        name: "sitemaps.coverage",
        title: "Read sitemap coverage",
        description: "How many offered URLs made the sitemap, with a per-type breakdown. Needs view on Admin.",
        input: {},
        output: "included, offered, and types with label, included, and offered."
      }
    ].map(&:freeze).freeze

    METRIC_TOOL_NAMES = %w[
      sitemaps-last_build_status
      sitemaps-last_build_age
      sitemaps-last_build_url_count
    ].freeze

    module_function

    def register!
      return unless defined?(::RecordingStudioMcp) && ::RecordingStudioMcp.respond_to?(:register_tool)

      ENDPOINT_TOOLS.each { |tool| register_tool(tool) }
    end

    def tool_names(api:)
      return [] unless api.to_s == API.to_s

      ENDPOINT_TOOLS.map { |tool| tool.fetch(:name) } + METRIC_TOOL_NAMES
    end

    def register_tool(tool)
      ::RecordingStudioMcp.register_tool(
        name: tool.fetch(:name),
        endpoint: tool.fetch(:name).to_sym,
        title: tool.fetch(:title),
        description: tool.fetch(:description),
        input: tool.fetch(:input),
        output: tool.fetch(:output)
      )
    end
    private_class_method :register_tool
  end
end
