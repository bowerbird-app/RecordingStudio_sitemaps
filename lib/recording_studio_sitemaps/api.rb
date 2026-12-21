# frozen_string_literal: true

require_relative "api/access"
require_relative "api/guard"
require_relative "api/params"
require_relative "api/rebuild"
require_relative "api/exclusions"
require_relative "api/build_history"
require_relative "api/coverage"

module RecordingStudioSitemaps
  # Registers operations endpoints when Recording Studio API is loaded.
  # MCP tools are registered separately by McpCopy when that gem is present.
  module Api
    NAME = "sitemaps.rebuild"
    PATH = "sitemaps/rebuild"
    API = :operations

    def self.query_parameter(name, description, type:, format: nil)
      schema = { type: type }
      schema[:format] = format if format
      {
        name: name,
        in: "query",
        required: false,
        description: description,
        schema: schema
      }
    end

    REBUILD_OPENAPI = {
      title: "Sitemap - Rebuild",
      summary: "Rebuild the public sitemap",
      description: "Writes a new sitemap generation log. Same action as Admin Rebuild. " \
                   "Needs view on Admin.",
      tags: ["Sitemaps"]
    }.freeze

    EXCLUSIONS_OPENAPI = {
      title: "Sitemap - Exclusions",
      summary: "List URLs left out of the sitemap",
      description: "Withheld entries from filters and built-in checks. Needs view on Admin.",
      tags: ["Sitemaps"],
      parameters: [
        Api.query_parameter("limit", "Page size. Default 100, max 500.", type: "integer"),
        Api.query_parameter("offset", "Rows to skip. Default 0.", type: "integer")
      ]
    }.freeze

    BUILD_HISTORY_OPENAPI = {
      title: "Sitemap - Build history",
      summary: "List sitemap generation logs",
      description: "Newest generation logs first. Does not include sitemap XML. Needs view on Admin.",
      tags: ["Sitemaps"],
      parameters: [
        Api.query_parameter("from", "Inclusive start of built_at. ISO-8601.", type: "string", format: "date-time"),
        Api.query_parameter("to", "Inclusive end of built_at. ISO-8601.", type: "string", format: "date-time"),
        Api.query_parameter("limit", "Page size. Default 25, max 100.", type: "integer"),
        Api.query_parameter("offset", "Rows to skip. Default 0.", type: "integer")
      ]
    }.freeze

    COVERAGE_OPENAPI = {
      title: "Sitemap - Coverage",
      summary: "Count included and offered sitemap URLs",
      description: "Included and offered counts, plus a per-type breakdown. Needs view on Admin.",
      tags: ["Sitemaps"]
    }.freeze

    ENDPOINTS = [
      { name: NAME, path: PATH, http_verb: :post, handler: Rebuild, openapi: REBUILD_OPENAPI },
      { name: "sitemaps.exclusions", path: "sitemaps/exclusions", http_verb: :get,
        handler: Exclusions, openapi: EXCLUSIONS_OPENAPI,
        input_contract: { fields: { limit: { type: :integer, required: false },
                                    offset: { type: :integer, required: false } } } },
      { name: "sitemaps.build_history", path: "sitemaps/build_history", http_verb: :get,
        handler: BuildHistory, openapi: BUILD_HISTORY_OPENAPI,
        input_contract: { fields: { from: { type: :string, required: false },
                                    to: { type: :string, required: false },
                                    limit: { type: :integer, required: false },
                                    offset: { type: :integer, required: false } } } },
      { name: "sitemaps.coverage", path: "sitemaps/coverage", http_verb: :get,
        handler: Coverage, openapi: COVERAGE_OPENAPI }
    ].freeze

    class << self
      def register!
        return unless defined?(::RecordingStudioApi)
        return unless RecordingStudioApi.configuration.api_names.include?(API.to_s)

        ENDPOINTS.each { |endpoint| register_endpoint!(endpoint) }
        true
      end

      def register_rebuild_endpoint!
        register_endpoint!(ENDPOINTS.first)
      end

      def register_endpoint!(endpoint)
        return if already_registered?(endpoint)

        kwargs = endpoint.slice(:http_verb, :path, :handler, :openapi, :input_contract)
        RecordingStudioApi.register_endpoint(
          endpoint.fetch(:name), api: API, required_role: :view, **kwargs
        )
      end

      def already_registered?(endpoint)
        existing = RecordingStudioApi.registered_endpoint(endpoint.fetch(:name), api: API)
        return false unless existing
        return true if existing.handler == endpoint.fetch(:handler)

        raise RecordingStudioApi::ConfigurationError, "API endpoint #{endpoint.fetch(:name)} is already registered"
      end
    end
  end
end
