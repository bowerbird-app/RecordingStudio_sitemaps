# frozen_string_literal: true

require "test_helper"

class McpCopyTest < Minitest::Test
  def test_tool_names_are_operations_only
    assert_equal [
      "sitemaps.rebuild",
      "sitemaps.exclusions",
      "sitemaps.build_history",
      "sitemaps.coverage",
      "sitemaps-last_build_status",
      "sitemaps-last_build_age",
      "sitemaps-last_build_url_count"
    ], RecordingStudioSitemaps::McpCopy.tool_names(api: :operations)

    assert_equal [], RecordingStudioSitemaps::McpCopy.tool_names(api: :public)
    assert_equal [], RecordingStudioSitemaps::McpCopy.tool_names(api: :admin)
  end

  def test_register_is_a_no_op_when_mcp_is_absent
    hide_mcp_constant

    refute defined?(::RecordingStudioMcp)
    assert_nil RecordingStudioSitemaps::McpCopy.register!
  ensure
    restore_mcp_constant
  end

  def test_register_is_a_no_op_when_register_tool_is_missing
    hide_mcp_constant
    Object.const_set(:RecordingStudioMcp, Module.new)

    refute_respond_to RecordingStudioMcp, :register_tool
    assert_nil RecordingStudioSitemaps::McpCopy.register!
  ensure
    restore_mcp_constant
  end

  def test_register_declares_the_four_endpoint_tools
    hide_mcp_constant
    tools = {}
    mcp = Module.new
    mcp.define_singleton_method(:register_tool) do |**registration|
      tools[registration.fetch(:name)] = registration
    end
    Object.const_set(:RecordingStudioMcp, mcp)

    RecordingStudioSitemaps::McpCopy.register!

    assert_equal %w[
      sitemaps.rebuild
      sitemaps.exclusions
      sitemaps.build_history
      sitemaps.coverage
    ], tools.keys
    tools.each do |name, tool|
      assert_equal name.to_sym, tool[:endpoint]
      assert tool[:title].present?
      assert tool[:description].present?
      refute_includes tool[:description], "AdminRoot"
    end
    refute tools.key?("sitemaps-last_build_status")
  ensure
    restore_mcp_constant
  end

  def test_gemspec_does_not_depend_on_mcp_or_api
    gemspec = File.read(File.expand_path("../recording_studio_sitemaps.gemspec", __dir__))
    engine = File.read(File.expand_path("../lib/recording_studio_sitemaps/engine.rb", __dir__))
    api = File.read(File.expand_path("../lib/recording_studio_sitemaps/api.rb", __dir__))

    refute_includes gemspec, "recording_studio_mcp"
    refute_includes gemspec, 'spec.add_dependency "recording_studio_api"'
    assert_includes engine, "[Admin, Metrics, Api, McpCopy].each(&:register!)"
    refute_includes api, "MCP advertises registered endpoints automatically"
  end

  private

  def hide_mcp_constant
    @saved_mcp = defined?(::RecordingStudioMcp) ? ::RecordingStudioMcp : :absent
    Object.send(:remove_const, :RecordingStudioMcp) if defined?(::RecordingStudioMcp)
  end

  def restore_mcp_constant
    Object.send(:remove_const, :RecordingStudioMcp) if defined?(::RecordingStudioMcp)
    return if @saved_mcp == :absent || @saved_mcp.nil?

    Object.const_set(:RecordingStudioMcp, @saved_mcp)
  end
end
