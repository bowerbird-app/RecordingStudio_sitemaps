# frozen_string_literal: true

require "test_helper"

class SitemapPublishConcurrencyTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(
      email: "sitemap-concurrent-#{SecureRandom.hex(4)}@example.com",
      password: "Password123!",
      password_confirmation: "Password123!"
    )
    Current.actor = @user
    @workspace = Workspace.create!(name: "Concurrent Workspace #{SecureRandom.hex(4)}")
    @root = RecordingStudio.create_root_recording!(@workspace, actor: @user)
    @page_ids = []
  end

  teardown do
    Current.actor = nil
  end

  test "concurrent publishes keep both locs" do
    first = draft_page!("Concurrent one", slug: "concurrent-one")
    second = draft_page!("Concurrent two", slug: "concurrent-two")
    RecordingStudioSitemaps.rebuild!(source: :test)
    commit_test_transaction!
    errors = []

    threads = [first, second].map do |item|
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          Current.actor = @user
          RecordingStudioPublishable::Services::Publishables::Update.call(
            parent_recording: item[:recording],
            actor: @user,
            attributes: { slug: item[:slug], status: "published", meta_robots: "index,follow" }
          )
        rescue StandardError => e
          errors << e
        end
      end
    end
    threads.each(&:join)

    assert_empty(errors.map(&:message))
    xml = RecordingStudioSitemaps::GenerationLog.latest_successful&.xml.to_s
    assert_includes xml, "concurrent-one"
    assert_includes xml, "concurrent-two"
  ensure
    delete_committed_rows!
    begin_test_transaction!
  end

  private

  def draft_page!(title, slug:)
    page = Page.create!(title: title)
    @page_ids << page.id
    page_recording = RecordingStudio.record!(
      action: "created",
      recordable: page,
      root_recording: @root,
      parent_recording: @root
    ).recording
    RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: page_recording,
      actor: @user,
      attributes: { slug: slug, status: "draft", meta_robots: "index,follow" }
    )
    { recording: page_recording, slug: slug }
  end

  def commit_test_transaction!
    connection = ActiveRecord::Base.connection
    connection.commit_transaction if connection.transaction_open?
  end

  def begin_test_transaction!
    connection = ActiveRecord::Base.connection
    connection.begin_transaction unless connection.transaction_open?
  end

  def delete_committed_rows!
    return unless @root

    connection = ActiveRecord::Base.connection
    root_id = connection.quote(@root.id)
    workspace_id = connection.quote(@workspace.id)
    user_id = connection.quote(@user.id)
    connection.execute("DELETE FROM recording_studio_events WHERE root_recording_id = #{root_id}")
    connection.execute(
      "DELETE FROM recording_studio_recordings WHERE root_recording_id = #{root_id} OR id = #{root_id}"
    )
    if @page_ids.any?
      connection.execute("DELETE FROM pages WHERE id IN (#{@page_ids.map { |id| connection.quote(id) }.join(', ')})")
    end
    connection.execute("DELETE FROM workspaces WHERE id = #{workspace_id}")
    connection.execute("DELETE FROM users WHERE id = #{user_id}")
  end
end
