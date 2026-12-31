# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class SitemapsAdminTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = User.find_or_create_by!(email: "sitemaps-admin@example.com") do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end
    seed_admin_and_pages!
    sign_in @user
    switch_to_admin_root!(@admin_recording)
  end

  test "admin sitemaps section lists coverage, findable pages, and missing pages" do
    coverage = RecordingStudioSitemaps::Coverage.snapshot

    get "/admin/sections/sitemaps"

    assert_response :success
    assert_select "html[lang=en][dir=ltr][data-theme=rounded]", count: 1
    assert_select "body[data-recording-studio-default-layout=true]", count: 1
    assert_includes response.body, "flat_pack/application"
    assert_includes response.body, "lg:grid-cols-4"
    refute_includes response.body, "widget_view_variant=compact"
    assert_includes response.body, RecordingStudioSitemaps::Admin.last_build_line
    assert_includes response.body, "Open sitemap"
    assert_includes response.body, "Rebuild"
    assert_select "a", text: /Last built/, count: 0
    assert_select "a", text: "Build history", count: 0
    assert_includes response.body, "Coverage"
    assert_includes response.body, "#{coverage.included} / #{coverage.offered}"
    assert_operator coverage.included, :>, 0
    assert_operator coverage.offered, :>, coverage.included
    assert_includes response.body, "In the sitemap"
    assert_includes response.body, "Getting Started"
    assert_includes response.body, "Page"
    assert_includes response.body, "Missing"
    assert_includes response.body, "Launch notes"
    assert_includes response.body, "Held for review"
    assert_includes response.body, "Open sitemap"
    assert_includes response.body, "Rebuild"
    assert_includes response.body, "flat-pack--chart-integer-ticks-value"
    assert_includes response.body, "Index size"
    assert_includes response.body, "Last build"
    assert_includes response.body, "ago"
    refute_includes response.body, "Result"
    refute_includes response.body, ">Age<"
    assert_select "a[href='/admin/screens/build_history'][aria-label='Open Build history']", count: 2
    assert_includes response.body, "Open Build history"
    assert_includes response.body, "Sitemaps Admin"
    refute_includes response.body, "+ Access"
    refute_includes response.body, "Sign out"
    refute_includes response.body, 'href="/users/sign_out"'
    refute_includes response.body, "/recording_studio_root_switchable/v1/root_switch"
    assert_select "a[href='/recording_studio_sitemaps/rebuild'][data-turbo-method=post]"
    refute_includes response.body, "Findable pages"
    refute_includes response.body, "Live but left out"
    refute_includes response.body, "total URLs ever"
    refute_includes response.body, "recordable"
    refute_includes response.body, "indexable?"
    refute_includes response.body, "Sign in"
  end

  test "rebuild action writes a log and returns to the sitemaps section" do
    assert_difference -> { RecordingStudioSitemaps::GenerationLog.count }, +1 do
      post "/recording_studio_sitemaps/rebuild"
    end

    follow_redirect! if response.redirect?

    assert_response :success
    assert_includes response.body, "Sitemap rebuilt."
    assert_predicate RecordingStudioSitemaps::GenerationLog.latest, :success?
  end

  test "build history screen shows the index chart and rebuild table" do
    write_history_logs!

    get "/admin/screens/build_history"

    assert_response :success
    assert_select "html[lang=en][dir=ltr][data-theme=rounded]", count: 1
    assert_select "body[data-recording-studio-default-layout=true]", count: 1
    assert_includes response.body, "Build history"
    assert_includes response.body, "Every rebuild, and whether the list grew or shrank."
    assert_includes response.body, 'name="start_date"'
    assert_includes response.body, 'name="end_date"'
    assert_includes response.body, 'name="date_range_preset"'
    assert_includes response.body, "last_30_days"
    assert_select "button[data-flat-pack-date-picker-preset=?]", "last_30_days", text: "Last 30 days"
    period = RecordingStudioAdmin::Period.from_preset_key(:last_30_days)
    raw_range = "#{period.start_date.iso8601} to #{period.end_date.iso8601}"
    assert_select "input[data-flat-pack--flatpack-date-picker-target=trigger][value=?]", "Last 30 days"
    assert_select "input[data-flat-pack--flatpack-date-picker-target=trigger][value=?]", raw_range, count: 0
    refute_includes css_select("input[data-flat-pack--flatpack-date-picker-target=trigger]").map { |input|
      input["value"]
    }.join, raw_range
    refute_includes response.body, "recording_studio_sitemaps/apexcharts"
    assert_includes response.body, "https://cdn.jsdelivr.net/npm/apexcharts@3.45.1/dist/apexcharts.esm.js"
    assert_includes response.body, "/admin/screens/build_history/chart"
    assert_includes response.body, "/admin/screens/build_history/table"
    refute_includes response.body, "Sign out"
    refute_includes response.body, 'href="/users/sign_out"'
    refute_includes response.body, "/recording_studio_root_switchable/v1/root_switch"
    refute_includes response.body, "recordable"

    get "/admin/screens/build_history/chart"
    assert_response :success
    stamp = RecordingStudioSitemaps::Admin.format_when(RecordingStudioSitemaps::GenerationLog.latest)
    assert_includes response.body, "Pages in the sitemap"
    assert_includes response.body, stamp
    assert_includes response.body, "flat-pack--chart-integer-ticks-value"
    # Admin / FlatPack integer_ticks now writes the whole-number y-axis.
    assert_includes response.body, "decimalsInFloat"
    assert_includes response.body, "stepSize"
    refute_match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/, response.body)

    get "/admin/screens/build_history/table"
    assert_response :success
    assert_includes response.body, "Each rebuild"
    assert_includes response.body, "When"
    assert_includes response.body, "Pages"
    assert_includes response.body, "Ok"
    assert_includes response.body, stamp
    refute_includes response.body, RecordingStudioSitemaps::Admin.format_when(@old_history_log)
    refute_includes response.body, "Worked"
    refute_includes response.body, "Worker"
  end

  test "rebuild is post-only" do
    assert_no_difference -> { RecordingStudioSitemaps::GenerationLog.count } do
      get "/recording_studio_sitemaps/rebuild"
    end

    assert_response :not_found
  end

  test "rebuild is forbidden without admin root access" do
    stranger = User.find_or_create_by!(email: "sitemaps-stranger@example.com") do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end
    sign_in stranger

    post "/recording_studio_sitemaps/rebuild"

    assert_response :forbidden
  end

  test "admin last build widget shows a failed newest write" do
    RecordingStudioSitemaps::GenerationLog.create!(
      built_at: Time.current,
      status: RecordingStudioSitemaps::GenerationLog::ERROR,
      url_count: 0,
      error_message: "Disk was full",
      source: "test"
    )

    get "/admin/sections/sitemaps"

    assert_response :success
    assert_includes response.body, "Last build"
    assert_includes response.body, "ago"
    refute_includes response.body, "Failed"
    assert_select "a[href='/admin/screens/build_history'][aria-label='Open Build history']", count: 2
    assert_includes response.body, "Open Build history"
    refute_includes response.body, "Disk was full"
  end

  private

  def seed_admin_and_pages!
    Current.actor = @user
    admin_root = AdminRoot.find_or_create_by!(name: "Admin")
    @admin_recording = RecordingStudio.create_root_recording!(admin_root, actor: @user)
    grant_admin_access_for_test!(recording: @admin_recording, actor: @user)

    workspace = Workspace.create!(name: "Admin Sitemap Workspace #{SecureRandom.hex(4)}")
    folder = Folder.create!(name: "Docs")
    indexable_page = Page.create!(title: "Getting Started")
    excluded_page = Page.create!(title: "Staff-only notes")
    held_page = Page.create!(title: "Launch notes")
    root = RecordingStudio.create_root_recording!(workspace, actor: @user)
    folder_recording = record_child(folder, root, root)
    indexable_recording = record_child(indexable_page, root, folder_recording)
    excluded_recording = record_child(excluded_page, root, folder_recording)
    held_recording = record_child(held_page, root, folder_recording)

    RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: indexable_recording,
      actor: @user,
      attributes: { slug: "getting-started", status: "published", meta_robots: "index,follow" }
    )
    RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: excluded_recording,
      actor: @user,
      attributes: { slug: "staff-only-notes", status: "published", meta_robots: "noindex,follow" }
    )
    RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: held_recording,
      actor: @user,
      attributes: { slug: "launch-notes", status: "published", meta_robots: "index,follow" }
    )
    RecordingStudioSitemaps.register_filter(:hold_launch) do |entry|
      entry.loc.to_s.include?("launch-notes") ? "Held for review" : true
    end
    RecordingStudioSitemaps.rebuild!(source: :test)
  ensure
    Current.actor = nil
  end

  def write_history_logs!
    RecordingStudioSitemaps::GenerationLog.delete_all
    @old_history_log = RecordingStudioSitemaps::GenerationLog.create!(
      built_at: 60.days.ago,
      status: RecordingStudioSitemaps::GenerationLog::SUCCESS,
      url_count: 9,
      source: "test"
    )
    RecordingStudioSitemaps::GenerationLog.create!(
      built_at: 2.days.ago,
      status: RecordingStudioSitemaps::GenerationLog::SUCCESS,
      url_count: 1,
      source: "test"
    )
    RecordingStudioSitemaps::GenerationLog.create!(
      built_at: 1.day.ago,
      status: RecordingStudioSitemaps::GenerationLog::SUCCESS,
      url_count: 2,
      source: "test"
    )
    RecordingStudioSitemaps.rebuild!(source: :test)
  end

  def switch_to_admin_root!(admin_recording)
    grant_view_for_root_switch!(@user)
    patch "/recording_studio_root_switchable/v1/root_switch", params: {
      scope: "all_workspaces",
      root_switch: {
        root_recording_id: admin_recording.id,
        return_to: "/"
      }
    }
  end

  def record_child(recordable, root_recording, parent_recording)
    RecordingStudio.record!(
      action: "created",
      recordable: recordable,
      root_recording: root_recording,
      parent_recording: parent_recording
    ).recording
  end
end
