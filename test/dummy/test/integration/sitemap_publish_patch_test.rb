# frozen_string_literal: true

require "test_helper"

class SitemapPublishPatchTest < ActionDispatch::IntegrationTest
  include ActiveSupport::Testing::TimeHelpers

  PATCH_QUERY_CEILING = 30
  PUBLISH_QUERY_CEILING = 80

  setup do
    @user = User.create!(
      email: "sitemap-patch-#{SecureRandom.hex(4)}@example.com",
      password: "Password123!",
      password_confirmation: "Password123!"
    )
    Current.actor = @user
    @workspace = Workspace.create!(name: "Patch Workspace #{SecureRandom.hex(4)}")
    @root = RecordingStudio.create_root_recording!(@workspace, actor: @user)
    @public_base_url = RecordingStudioSitemaps.configuration.public_base_url
  end

  teardown do
    RecordingStudioSitemaps.configuration.public_base_url = @public_base_url
    Current.actor = nil
  end

  test "publishing one page adds only that loc and leaves the rest" do
    publish_page!("First guide", slug: "first-guide")
    publish_page!("Second guide", slug: "second-guide")
    xml_before = served_xml
    count_before = loc_count(xml_before)

    assert_includes xml_before, "first-guide"
    assert_includes xml_before, "second-guide"

    publish_page!("Third guide", slug: "third-guide")
    xml_after = served_xml

    assert_includes xml_after, "first-guide"
    assert_includes xml_after, "second-guide"
    assert_includes xml_after, "third-guide"
    assert_equal count_before + 1, loc_count(xml_after)
  end

  test "an extra registered source is not written on publish" do
    publish_page!("Kept guide", slug: "kept-for-source")
    RecordingStudioSitemaps.register_source(:extra_on_publish) do |batch|
      batch << RecordingStudioSitemaps::Entry.new(
        loc: "#{RecordingStudioSitemaps.configuration.public_base_url}/only-on-rebuild",
        title: "Only on rebuild"
      )
    end

    publish_page!("Patched guide", slug: "patched-guide")
    xml = served_xml

    assert_includes xml, "kept-for-source"
    assert_includes xml, "patched-guide"
    refute_includes xml, "only-on-rebuild"

    RecordingStudioSitemaps.rebuild!(source: :test)

    assert_includes served_xml, "only-on-rebuild"
  end

  test "unpublishing removes that loc and leaves the rest" do
    publish_page!("Kept guide", slug: "kept-guide")
    gone = publish_page!("Gone guide", slug: "gone-guide")

    assert_includes served_xml, "kept-guide"
    assert_includes served_xml, "gone-guide"

    unpublish_page!(gone[:recording], slug: "gone-guide")
    xml = served_xml

    assert_includes xml, "kept-guide"
    refute_includes xml, "gone-guide"
  end

  test "noindex removes that loc and leaves the rest" do
    publish_page!("Kept guide", slug: "kept-noindex")
    hidden = publish_page!("Hidden guide", slug: "hidden-guide")

    RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: hidden[:recording],
      actor: @user,
      attributes: { slug: "hidden-guide", status: "published", meta_robots: "noindex,follow" }
    )
    xml = served_xml

    assert_includes xml, "kept-noindex"
    refute_includes xml, "hidden-guide"
  end

  test "a slug change replaces the old loc and leaves the rest" do
    publish_page!("Kept guide", slug: "kept-slug")
    moved = publish_page!("Moved guide", slug: "old-slug")

    RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: moved[:recording],
      actor: @user,
      attributes: { slug: "new-slug", status: "published", meta_robots: "index,follow" }
    )
    xml = served_xml

    assert_includes xml, "kept-slug"
    refute_includes xml, "old-slug"
    assert_includes xml, "new-slug"
  end

  test "a slug change with a blank public_base_url uses the previous loc" do
    publish_page!("Kept guide", slug: "kept-blank-base")
    moved = publish_page!("Moved guide", slug: "old-blank-slug")
    RecordingStudioSitemaps.configuration.public_base_url = nil

    RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: moved[:recording],
      actor: @user,
      attributes: { slug: "new-blank-slug", status: "published", meta_robots: "index,follow" }
    )
    xml = served_xml

    assert_includes xml, "kept-blank-base"
    refute_includes xml, "old-blank-slug"
    assert_includes xml, "new-blank-slug"
  end

  test "a nested page loc is patched" do
    folder = Folder.create!(name: "Docs #{SecureRandom.hex(3)}")
    folder_recording = RecordingStudio.record!(
      action: "created",
      recordable: folder,
      root_recording: @root,
      parent_recording: @root
    ).recording
    nested = publish_page!("Nested guide", slug: "nested-guide", parent_recording: folder_recording)

    assert_includes served_xml, "nested-guide"
    assert_includes served_xml, nested[:page].indexable_url
  end

  test "the first publish after an empty log lists every page" do
    publish_page!("Already one", slug: "already-one")
    publish_page!("Already two", slug: "already-two")
    RecordingStudioSitemaps::GenerationLog.delete_all

    publish_page!("After empty", slug: "after-empty")
    xml = served_xml

    assert_includes xml, "already-one"
    assert_includes xml, "already-two"
    assert_includes xml, "after-empty"
    refute_equal 1, loc_count(xml)
  end

  test "a closed urlset that is not this gem's blob rebuilds instead of patching" do
    publish_page!("Seeded guide", slug: "seeded-guide")
    RecordingStudioSitemaps::GenerationLog.successful.update_all(xml: "<urlset></urlset>")

    publish_page!("After junk", slug: "after-junk")
    xml = served_xml

    assert_includes xml, "seeded-guide"
    assert_includes xml, "after-junk"
  end

  test "lastmod refreshes only the patched loc" do
    first_at = 2.minutes.ago.change(usec: 0)
    second_at = 1.minute.ago.change(usec: 0)
    patched_at = Time.current.change(usec: 0)
    first = publish_page!("First lastmod", slug: "first-lastmod", publish_at: first_at)
    publish_page!("Second lastmod", slug: "second-lastmod", publish_at: second_at)
    before_second = loc_block(served_xml, "second-lastmod")

    RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: first[:recording],
      actor: @user,
      attributes: {
        slug: "first-lastmod-moved",
        status: "published",
        meta_robots: "index,follow",
        publish_at: patched_at.iso8601
      }
    )
    xml = served_xml

    assert_equal before_second, loc_block(xml, "second-lastmod")
    assert_includes loc_block(xml, "second-lastmod"), "<lastmod>#{second_at.xmlschema}</lastmod>"
    assert_includes loc_block(xml, "first-lastmod-moved"), "<lastmod>#{patched_at.xmlschema}</lastmod>"
    refute_includes xml, "first-lastmod</loc>"
  end

  test "a real SQL error in the sitemap patch does not roll back the publish" do
    publish_page!("Good guide", slug: "good-before-sql")
    good_xml = served_xml
    boom = lambda do |*|
      RecordingStudioSitemaps::GenerationLog.connection.execute("SELECT from")
    end

    published = nil
    stub_singleton_method(RecordingStudioSitemaps::GenerationWriter, :success, boom) do
      published = publish_page!("Still published", slug: "still-published")
    end

    assert published[:page].reload.published?
    assert_equal RecordingStudioSitemaps::GenerationLog::ERROR, RecordingStudioSitemaps::GenerationLog.latest.status
    assert_equal "Failed", RecordingStudioSitemaps::GenerationLog.latest.error_message
    assert_equal good_xml, served_xml
    refute_includes served_xml, "still-published"
  end

  test "a CDN public_base_url does not rewrite an absolute indexable_url" do
    published = publish_page!("Cdn guide", slug: "cdn-guide")
    site_loc = published[:page].reload.indexable_url
    RecordingStudioSitemaps.configuration.public_base_url = "https://cdn.example.com"
    RecordingStudioSitemaps.rebuild!(source: :test)
    xml = served_xml

    assert site_loc.start_with?("http://www.example.com")
    refute_includes xml, "https://cdn.example.com"
    refute_includes xml, "cdn-guide"
  end

  test "Patch.call query count stays under a ceiling that a full rebuild of a large site exceeds" do
    # Publishable now walks Page.indexable in batches of 500, so 16 pages is one
    # rebuild batch and no longer exceeds PATCH_QUERY_CEILING. Use a site larger
    # than one batch so rebuild has to walk a second batch.
    publish_many(RecordingStudioSitemaps::Sources::Publishable::BATCH_SIZE + 1)
    RecordingStudioSitemaps.rebuild!(source: :test)
    extra = publish_page!("Ceiling extra", slug: "ceiling-extra-#{SecureRandom.hex(3)}")
    event = extra[:recording].reload.publishable_child_recording.events.timeline.first
    patch_queries = query_count do
      RecordingStudioSitemaps::Services::Patch.call(event: event)
    end
    rebuild_queries = query_count { RecordingStudioSitemaps.rebuild!(source: :test) }

    assert_operator patch_queries, :>, 0
    assert_operator patch_queries, :<=, PATCH_QUERY_CEILING
    assert_operator rebuild_queries, :>, patch_queries
    assert_operator rebuild_queries - patch_queries, :>=, 5
  end

  test "a publish query count does not grow with sitemap size" do
    publish_many(4)
    RecordingStudioSitemaps.rebuild!(source: :test)
    small = query_count { publish_page!("Small extra", slug: "small-extra-#{SecureRandom.hex(3)}") }

    publish_many(12)
    RecordingStudioSitemaps.rebuild!(source: :test)
    large = query_count { publish_page!("Large extra", slug: "large-extra-#{SecureRandom.hex(3)}") }

    assert_operator small, :>, 0
    assert_operator small, :<=, PUBLISH_QUERY_CEILING
    assert_operator large, :<=, PUBLISH_QUERY_CEILING
    assert_operator (large - small).abs, :<, 25
  end

  private

  def publish_many(count)
    count.times do |index|
      publish_page!("Bulk #{index} #{SecureRandom.hex(2)}", slug: "bulk-#{index}-#{SecureRandom.hex(3)}")
    end
  end

  def publish_page!(title, slug:, parent_recording: @root, publish_at: nil)
    page = Page.create!(title: title)
    page_recording = RecordingStudio.record!(
      action: "created",
      recordable: page,
      root_recording: @root,
      parent_recording: parent_recording
    ).recording
    attributes = { slug: slug, status: "published", meta_robots: "index,follow" }
    attributes[:publish_at] = publish_at.iso8601 if publish_at
    RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: page_recording,
      actor: @user,
      attributes: attributes
    )
    { page: page.reload, recording: page_recording, title: title }
  end

  def unpublish_page!(page_recording, slug:)
    RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: page_recording,
      actor: @user,
      attributes: { slug: slug, status: "draft", meta_robots: "index,follow" }
    )
  end

  def served_xml
    get "/sitemap.xml"
    assert_response :success
    response.body
  end

  def loc_count(xml)
    xml.scan("<url>").size
  end

  def loc_block(xml, slug)
    xml.scan(%r{<url>.*?</url>}m).find { |block| block.include?(slug) }
  end

  def stub_singleton_method(target, method_name, replacement)
    singleton = target.singleton_class
    original = target.method(method_name)
    singleton.define_method(method_name) do |*args, **kwargs, &block|
      replacement.call(*args, **kwargs, &block)
    end
    yield
  ensure
    singleton.define_method(method_name, original)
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
