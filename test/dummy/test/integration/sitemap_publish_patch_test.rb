# frozen_string_literal: true

require "test_helper"

class SitemapPublishPatchTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(
      email: "sitemap-patch-#{SecureRandom.hex(4)}@example.com",
      password: "Password123!",
      password_confirmation: "Password123!"
    )
    Current.actor = @user
    @workspace = Workspace.create!(name: "Patch Workspace #{SecureRandom.hex(4)}")
    @root = RecordingStudio.create_root_recording!(@workspace, actor: @user)
  end

  teardown do
    Current.actor = nil
  end

  test "publishing one page adds only that loc and leaves the rest" do
    publish_page!("First guide", slug: "first-guide")
    publish_page!("Second guide", slug: "second-guide")
    xml_before = latest_xml
    count_before = loc_count(xml_before)

    assert_includes xml_before, "first-guide"
    assert_includes xml_before, "second-guide"

    walks = 0
    original = RecordingStudioSitemaps::Collection.method(:each_decision)
    begin
      RecordingStudioSitemaps::Collection.define_singleton_method(:each_decision) do |*args, **kwargs, &block|
        walks += 1
        original.call(*args, **kwargs, &block)
      end
      publish_page!("Third guide", slug: "third-guide")
    ensure
      RecordingStudioSitemaps::Collection.define_singleton_method(:each_decision, original)
    end

    xml_after = latest_xml
    assert_equal 0, walks
    assert_includes xml_after, "first-guide"
    assert_includes xml_after, "second-guide"
    assert_includes xml_after, "third-guide"
    assert_equal count_before + 1, loc_count(xml_after)
  end

  test "unpublishing removes that loc and leaves the rest" do
    publish_page!("Kept guide", slug: "kept-guide")
    gone = publish_page!("Gone guide", slug: "gone-guide")

    assert_includes latest_xml, "kept-guide"
    assert_includes latest_xml, "gone-guide"

    unpublish_page!(gone[:recording], slug: "gone-guide")

    xml = latest_xml
    assert_includes xml, "kept-guide"
    refute_includes xml, "gone-guide"
  end

  test "a publish query count does not grow with sitemap size" do
    publish_many(4)
    RecordingStudioSitemaps.rebuild!(source: :test)
    small = query_count { publish_page!("Small extra", slug: "small-extra-#{SecureRandom.hex(3)}") }

    publish_many(12)
    RecordingStudioSitemaps.rebuild!(source: :test)
    large = query_count { publish_page!("Large extra", slug: "large-extra-#{SecureRandom.hex(3)}") }

    assert_operator small, :>, 0
    assert_operator (large - small).abs, :<, 25
  end

  test "a full rebuild query count does not grow with each extra page" do
    publish_many(4)
    small = query_count { RecordingStudioSitemaps.rebuild!(source: :test) }

    publish_many(12)
    large = query_count { RecordingStudioSitemaps.rebuild!(source: :test) }

    assert_operator small, :>, 0
    assert_operator (large - small).abs, :<, 15
  end

  private

  def publish_many(count)
    count.times do |index|
      publish_page!("Bulk #{index} #{SecureRandom.hex(2)}", slug: "bulk-#{index}-#{SecureRandom.hex(3)}")
    end
  end

  def publish_page!(title, slug:)
    page = Page.create!(title: title)
    page_recording = RecordingStudio.record!(
      action: "created",
      recordable: page,
      root_recording: @root,
      parent_recording: @root
    ).recording
    RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: page_recording,
      actor: @user,
      attributes: { slug: slug, status: "published", meta_robots: "index,follow" }
    )
    { page: page, recording: page_recording, title: title }
  end

  def unpublish_page!(page_recording, slug:)
    RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: page_recording,
      actor: @user,
      attributes: { slug: slug, status: "draft", meta_robots: "index,follow" }
    )
  end

  def latest_xml
    RecordingStudioSitemaps::GenerationLog.latest_successful&.xml.to_s
  end

  def loc_count(xml)
    xml.scan("<url>").size
  end

  def query_count
    count = 0
    callback = lambda do |_name, _started, _finished, _id, payload|
      sql = payload[:sql].to_s
      next if payload[:cached]
      next if sql.match?(/\A\s*(BEGIN|COMMIT|ROLLBACK|SAVEPOINT|RELEASE)/i)
      next if payload[:name].to_s == "SCHEMA"

      count += 1
    end
    ActiveSupport::Notifications.subscribed(callback, "sql.active_record") { yield }
    count
  end
end
