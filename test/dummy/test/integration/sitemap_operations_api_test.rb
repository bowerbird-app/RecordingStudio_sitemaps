# frozen_string_literal: true

require "test_helper"

class SitemapOperationsApiTest < ActionDispatch::IntegrationTest
  OPERATIONS_ROOT = "/recording_studio_api/apis/operations/v1"
  PUBLIC_ROOT = "/recording_studio_api/api/v1"
  READ_PATHS = %w[sitemaps/exclusions sitemaps/build_history sitemaps/coverage].freeze

  setup do
    @staff = User.find_or_create_by!(email: "sitemap-operations-api-staff@example.com") do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end
    Current.actor = @staff
    @admin_root_recordable = AdminRoot.find_or_create_by!(name: "Admin")
    @admin_root = RecordingStudio.create_root_recording!(@admin_root_recordable, actor: @staff)
    grant_admin_access_for_test!(recording: @admin_root, actor: @staff)
    @workspace = Workspace.find_or_create_by!(name: "Sitemap operations API workspace")
    @workspace_root = RecordingStudio.create_root_recording!(@workspace, actor: @staff)
    unless RecordingStudioAccessible.authorized?(actor: @staff, recording: @workspace_root, role: :view)
      grant_admin_access_for_test!(recording: @workspace_root, actor: @staff, role: "admin")
    end
  end

  teardown do
    Current.actor = nil
    RecordingStudioSitemaps.unregister_filter(:hold_launch)
  end

  test "public API cannot reach operations sitemap endpoints" do
    issued = issue_token(access_point: @workspace_root, actor: @staff, role: :view, api: :public)

    (READ_PATHS + ["sitemaps/rebuild"]).each do |path|
      if path == "sitemaps/rebuild"
        post "#{OPERATIONS_ROOT}/#{path}", headers: bearer_headers(issued.fetch(:token)), as: :json
      else
        get "#{OPERATIONS_ROOT}/#{path}", headers: bearer_headers(issued.fetch(:token)), as: :json
      end
      refute_equal 200, response.status, path
    end

    READ_PATHS.each do |path|
      get "#{PUBLIC_ROOT}/#{path}", headers: bearer_headers(issued.fetch(:token)), as: :json
      assert_response :not_found, path
    end
    post "#{PUBLIC_ROOT}/sitemaps/rebuild", headers: bearer_headers(issued.fetch(:token)), as: :json
    assert_response :not_found

    %w[sitemaps.rebuild sitemaps.exclusions sitemaps.build_history sitemaps.coverage].each do |name|
      assert_nil RecordingStudioApi.registered_endpoint(name, api: :public)
      refute_nil RecordingStudioApi.registered_endpoint(name, api: :operations)
    end
  end

  test "read endpoints return 403 without Admin view" do
    issued = issue_operations_token
    RecordingStudio::Access.where(id: issued.fetch(:access_recording).recordable_id).update_all(role: "")

    READ_PATHS.each do |path|
      get "#{OPERATIONS_ROOT}/#{path}", headers: bearer_headers(issued.fetch(:token)), as: :json
      assert_response :forbidden, path
    end
  end

  test "read endpoints return 404 for a foreign root" do
    foreign_admin = AdminRoot.create!(name: "Foreign Admin #{SecureRandom.hex(4)}")
    foreign_root = RecordingStudio.create_root_recording!(foreign_admin, actor: @staff)
    grant_admin_access_for_test!(recording: foreign_root, actor: @staff)
    issued = issue_token(access_point: foreign_root, actor: @staff, role: :view, api: :operations)

    READ_PATHS.each do |path|
      get "#{OPERATIONS_ROOT}/#{path}", headers: bearer_headers(issued.fetch(:token)), as: :json
      assert_response :not_found, path
    end
  end

  test "parameterized operations endpoints declare input contracts" do
    exclusions = RecordingStudioApi.registered_endpoint("sitemaps.exclusions", api: :operations)
    history = RecordingStudioApi.registered_endpoint("sitemaps.build_history", api: :operations)
    rebuild = RecordingStudioApi.registered_endpoint("sitemaps.rebuild", api: :operations)
    coverage = RecordingStudioApi.registered_endpoint("sitemaps.coverage", api: :operations)

    assert_equal(
      {
        limit: { type: :integer, required: false },
        offset: { type: :integer, required: false }
      },
      exclusions.input_contract.as_json.fetch(:fields)
    )
    assert_equal(
      {
        from: { type: :string, required: false },
        to: { type: :string, required: false },
        limit: { type: :integer, required: false },
        offset: { type: :integer, required: false }
      },
      history.input_contract.as_json.fetch(:fields)
    )
    assert_nil rebuild.input_contract
    assert_nil coverage.input_contract
  end

  test "exclusions lists withheld pages and omits recording ids" do
    unpublished = publish_page!("Draft notes", slug: "draft-notes", status: "draft")
    hidden = publish_page!("Hidden notes", slug: "hidden-notes", meta_robots: "noindex,follow")
    held = publish_page!("Launch notes", slug: "launch-notes")
    RecordingStudioSitemaps.register_filter(:hold_launch) do |entry|
      entry.loc.to_s.include?("launch-notes") ? "Held for review" : true
    end
    RecordingStudioSitemaps.rebuild!(source: :test)

    get "/sitemap.xml"
    assert_response :success
    refute_includes response.body, "draft-notes"
    refute_includes response.body, "hidden-notes"
    refute_includes response.body, "launch-notes"

    issued = issue_operations_token
    get "#{OPERATIONS_ROOT}/sitemaps/exclusions", headers: bearer_headers(issued.fetch(:token)), as: :json
    assert_response :success, response.body

    body = response.parsed_body
    items = body.fetch("items")
    held_row = items.find { |row| row["title"] == held.title }
    refute_nil held_row
    assert_equal %w[detail filter_name loc reason title], held_row.keys.sort
    assert_equal "hold_launch", held_row.fetch("filter_name")
    assert_equal "Held for review", held_row.fetch("reason")
    assert_includes held_row.fetch("detail"), "Held for review"
    refute held_row.key?("recording")
    refute held_row.key?("recording_id")
    refute held_row.key?("id")
    items.each do |row|
      refute_includes row.values.map(&:to_s), unpublished.id.to_s
      refute_includes row.values.map(&:to_s), hidden.id.to_s
      refute_equal "None in the sitemap", row["detail"]
      refute_equal "None in the sitemap", row["reason"]
    end
    refute_includes response.body, "None in the sitemap"
    assert_equal RecordingStudioSitemaps::Exclusions.items.size, body.fetch("total")
    assert_operator body.fetch("total"), :>=, 1
  end

  test "exclusions pages with limit and offset" do
    3.times do |index|
      publish_page!("Held #{index}", slug: "held-page-#{index}")
    end
    RecordingStudioSitemaps.register_filter(:hold_launch) do |entry|
      entry.loc.to_s.include?("held-page-") ? "Held for review" : true
    end

    issued = issue_operations_token
    get "#{OPERATIONS_ROOT}/sitemaps/exclusions",
        params: { limit: 1, offset: 1 },
        headers: bearer_headers(issued.fetch(:token)),
        as: :json
    assert_response :success, response.body

    body = response.parsed_body
    assert_equal 1, body.fetch("items").size
    assert_equal RecordingStudioSitemaps::Exclusions.items.size, body.fetch("total")
    assert_operator body.fetch("total"), :>=, 3
  end

  test "build history pages, filters by date, and omits xml" do
    RecordingStudioSitemaps::GenerationLog.delete_all
    older = log!(built_at: Time.utc(2026, 1, 1, 12), url_count: 1, xml: "<urlset>old</urlset>")
    middle = log!(built_at: Time.utc(2026, 2, 1, 12), url_count: 2, xml: "<urlset>mid</urlset>")
    newest = log!(built_at: Time.utc(2026, 3, 1, 12), url_count: 3, xml: "<urlset>new</urlset>")

    issued = issue_operations_token
    get "#{OPERATIONS_ROOT}/sitemaps/build_history",
        params: { limit: 1, offset: 1 },
        headers: bearer_headers(issued.fetch(:token)),
        as: :json
    assert_response :success, response.body
    page = response.parsed_body
    assert_equal 3, page.fetch("total")
    assert_equal 1, page.fetch("items").size
    assert_equal middle.id, page.fetch("items").first.fetch("id")
    refute page.fetch("items").first.key?("xml")
    refute_includes response.body, "<urlset>"

    get "#{OPERATIONS_ROOT}/sitemaps/build_history",
        params: { from: "2026-02-01T00:00:00Z", to: "2026-02-28T23:59:59Z" },
        headers: bearer_headers(issued.fetch(:token)),
        as: :json
    assert_response :success, response.body
    filtered = response.parsed_body
    assert_equal 1, filtered.fetch("total")
    assert_equal [middle.id], filtered.fetch("items").map { |row| row.fetch("id") }
    assert_equal %w[built_at error_message id source status url_count],
                 filtered.fetch("items").first.keys.sort
    refute_equal older.id, filtered.fetch("items").first.fetch("id")
    refute_equal newest.id, filtered.fetch("items").first.fetch("id")
  end

  test "coverage returns included offered and per-type counts" do
    publish_page!("Visible page", slug: "visible-page")
    publish_page!("Launch notes", slug: "launch-notes")
    RecordingStudioSitemaps.register_filter(:hold_launch) do |entry|
      entry.loc.to_s.include?("launch-notes") ? "Held for review" : true
    end

    snapshot = RecordingStudioSitemaps::Coverage.snapshot
    issued = issue_operations_token
    get "#{OPERATIONS_ROOT}/sitemaps/coverage", headers: bearer_headers(issued.fetch(:token)), as: :json
    assert_response :success, response.body

    body = response.parsed_body
    assert_equal snapshot.included, body.fetch("included")
    assert_equal snapshot.offered, body.fetch("offered")
    assert_equal snapshot.types.map(&:label), body.fetch("types").map { |row| row.fetch("label") }
    body.fetch("types").each do |row|
      assert_equal %w[included label offered], row.keys.sort
    end
    assert_operator body.fetch("offered"), :>=, body.fetch("included")
  end

  private

  def issue_operations_token
    issued = issue_token(access_point: @admin_root, actor: @staff, role: :view, api: :operations)
    grant_admin_access_for_test!(
      recording: @admin_root,
      actor: issued.fetch(:api_client),
      role: "view"
    )
    issued
  end

  def bearer_headers(token)
    { "Authorization" => "Bearer #{token}", "Accept" => "application/json" }
  end

  def issue_token(access_point:, actor:, role:, api:)
    original = RecordingStudioAccessible.configuration.access_management_authorizer
    RecordingStudioAccessible.configuration.access_management_authorizer = ->(**) { true }
    provision = RecordingStudioApi::Services::ProvisionApiClient.call(
      access_point_recording: access_point,
      manager_actor: actor,
      role: role,
      name: "Sitemap operations #{api} #{SecureRandom.hex(4)}"
    )
    raise provision.error unless provision.success?

    client_api = provision.value.fetch(:credential).api_client.api_key
    token_result = RecordingStudioApi::Services::IssueOauthAccessToken.call(
      grant_type: "client_credentials",
      client_id: provision.value.fetch(:credential).oauth_client_id,
      client_secret: provision.value.fetch(:token),
      api: client_api
    )
    raise token_result.error.to_s unless token_result.success?

    {
      token: token_result.value.fetch(:access_token),
      access_recording: provision.value.fetch(:access_recording),
      api_client: provision.value.fetch(:api_client)
    }
  ensure
    RecordingStudioAccessible.configuration.access_management_authorizer = original
  end

  def publish_page!(title, slug:, status: "published", meta_robots: "index,follow")
    workspace = Workspace.create!(name: "Operations Workspace #{SecureRandom.hex(4)}")
    page = Page.create!(title: title)
    root = RecordingStudio.create_root_recording!(workspace, actor: @staff)
    page_recording = RecordingStudio.record!(
      action: "created",
      recordable: page,
      root_recording: root,
      parent_recording: root
    ).recording

    RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: page_recording,
      actor: @staff,
      attributes: { slug: slug, status: status, meta_robots: meta_robots }
    )
    page
  end

  def log!(built_at:, url_count:, xml:)
    RecordingStudioSitemaps::GenerationLog.create!(
      built_at: built_at,
      status: RecordingStudioSitemaps::GenerationLog::SUCCESS,
      url_count: url_count,
      source: "test",
      xml: xml
    )
  end
end
