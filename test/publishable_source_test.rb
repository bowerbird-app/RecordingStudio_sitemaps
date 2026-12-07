# frozen_string_literal: true

require "test_helper"

class PublishableSourceTest < Minitest::Test
  Recordable = Struct.new(:id, :indexable_url, :title, :publish_at, keyword_init: true) do
    def current_publishable_for_index
      Struct.new(:publish_at).new(publish_at)
    end
  end

  class BatchingRelation
    def initialize(rows)
      @rows = rows
    end

    def in_batches(of:)
      @rows.each_slice(of) { |slice| yield Batch.new(slice) }
    end

    def to_a
      raise "loaded every row"
    end

    class Batch
      def initialize(rows)
        @rows = rows
      end

      def to_a
        @rows
      end
    end
  end

  class BareList
    def initialize(rows)
      @rows = rows
    end

    def to_ary
      @rows
    end
  end

  class ChildRelation
    def initialize(rows)
      @rows = rows
    end

    def where(*)
      self
    end

    def includes(*)
      self
    end

    def order(*)
      self
    end

    def each_with_object(memo)
      @rows.each { |row| yield row, memo }
      memo
    end
  end

  class RecordingScope
    def initialize(rows)
      @rows = rows
    end

    def where(*)
      self
    end

    def order(*)
      self
    end

    def each_with_object(memo)
      @rows.each { |row| yield row, memo }
      memo
    end
  end

  def test_indexable_types_skip_types_without_indexable
    entries = []
    source = source_for(entries)

    RecordingStudio.configuration.stub(:recordable_types, %w[String Object MissingType]) do
      source.call
    end

    assert_empty entries
  end

  def test_entries_use_public_url_publish_time_title_and_recording
    published_at = Time.utc(2026, 8, 21, 9, 0, 0)
    recordable = Recordable.new(
      id: 7,
      indexable_url: "/published/abc/getting-started",
      title: "Getting Started",
      publish_at: published_at
    )
    recording = Object.new
    entries = collect(recordable, recording)

    assert_equal 1, entries.size
    assert_equal "https://site.test/published/abc/getting-started", entries.first.loc
    assert_equal published_at, entries.first.lastmod
    assert_equal "Getting Started", entries.first.title
    assert_equal "Page", entries.first.type
    assert_equal recording, entries.first.recording
  end

  def test_entries_without_in_batches_still_load_and_attach_recordings
    recordable = Recordable.new(id: 7, indexable_url: "/one", title: "One", publish_at: nil)
    recording = Struct.new(:recordable_id).new(7)
    scope = RecordingScope.new([recording])
    entries = []
    source = source_for(entries)
    type = fake_type(BareList.new([recordable]))

    model = Class.new do
      class << self
        attr_accessor :scope

        def where(**)
          scope
        end

        def column_names
          %w[id trashed_at]
        end
      end
    end
    model.scope = scope
    if RecordingStudio.const_defined?(:Recording, false)
      @previous_recording = RecordingStudio.const_get(:Recording, false)
      RecordingStudio.send(:remove_const, :Recording)
    end
    RecordingStudio.const_set(:Recording, model)

    RecordingStudioSitemaps.configuration.stub(:public_base_url, "https://site.test") do
      source.stub(:indexable_types, [type]) do
        RecordingStudio.stub(:recordable_type_label, "Page") { source.call }
      end
    end
  ensure
    RecordingStudio.send(:remove_const, :Recording) if RecordingStudio.const_defined?(:Recording, false)
    RecordingStudio.const_set(:Recording, @previous_recording) if @previous_recording

    assert_equal recording, entries.first.recording
  end

  def test_entry_for_event_uses_canonical_url_and_publish_time
    page = Recordable.new(id: 3, indexable_url: "/ignored", title: "Guide", publish_at: nil)
    publishable = Struct.new(:canonical_url, :publish_at).new("/published/abc/guide", Time.utc(2026, 9, 1))
    child = Struct.new(:recordable, :id).new(publishable, "child-id")
    parent = Struct.new(:recordable).new(page)
    child.define_singleton_method(:parent_recording) { parent }
    event = Struct.new(:recording, :previous_recordable).new(child, nil)
    source = source_for([])

    RecordingStudioSitemaps.configuration.stub(:public_base_url, "https://site.test") do
      RecordingStudio.stub(:recordable_type_label, "Page") do
        entry = source.entry_for_event(event)

        assert_equal "https://site.test/published/abc/guide", entry.loc
        assert_equal Time.utc(2026, 9, 1), entry.lastmod
        assert_equal "Guide", entry.title
        assert_equal parent, entry.recording
      end
    end
  end

  def test_stale_locs_for_event_returns_the_previous_canonical_when_it_changed
    page = Recordable.new(id: 3, indexable_url: "/new", title: "Guide", publish_at: nil)
    current = Struct.new(:canonical_url, :publish_at).new("/new", nil)
    previous = Struct.new(:canonical_url, :publish_at).new("/old", nil)
    child = Struct.new(:recordable, :id).new(current, "child-id")
    parent = Struct.new(:recordable).new(page)
    child.define_singleton_method(:parent_recording) { parent }
    event = Struct.new(:recording, :previous_recordable).new(child, previous)
    source = source_for([])

    RecordingStudioSitemaps.configuration.stub(:public_base_url, "https://site.test") do
      stale = source.stale_locs_for_event(event, keep: "https://site.test/new")

      assert_equal ["https://site.test/old"], stale
    end
  end

  def test_entry_for_event_uses_publishable_routing_when_canonical_is_blank
    page = Recordable.new(id: 3, indexable_url: "/fallback", title: "Guide", publish_at: nil)
    publishable = Struct.new(:canonical_url, :publish_at, :slug).new(nil, nil, "guide")
    child = Struct.new(:recordable, :id).new(publishable, "uuid-1")
    parent = Struct.new(:recordable).new(page)
    child.define_singleton_method(:parent_recording) { parent }
    event = Struct.new(:recording, :previous_recordable).new(child, nil)
    source = source_for([])

    RecordingStudioSitemaps.configuration.stub(:public_base_url, "https://site.test") do
      RecordingStudio.stub(:recordable_type_label, "Page") do
        RecordingStudioPublishable::Routing.stub(
          :path_for,
          ->(**) { "/published/uuid-1/guide" }
        ) do
          entry = source.entry_for_event(event)

          assert_equal "https://site.test/published/uuid-1/guide", entry.loc
        end
      end
    end
  end

  def test_children_for_loads_one_child_per_parent
    child = Struct.new(:parent_recording_id, :id).new(11, 99)
    relation = ChildRelation.new([child])
    model = Class.new do
      class << self
        attr_accessor :relation

        def where(*)
          relation
        end

        def column_names
          %w[id]
        end
      end
    end
    model.relation = relation
    parent = Object.new
    parent.define_singleton_method(:id) { 11 }
    parent.define_singleton_method(:is_a?) { |klass| klass == ActiveRecord::Base }
    source = source_for([])

    map = source.stub(:recording_model, model) do
      source.send(:children_for, [parent])
    end

    assert_equal child, map[11]
  end

  def test_indexable_event_asks_the_parent_type
    page_class = Class.new do
      def self.indexable
        self
      end

      def self.where(*)
        self
      end

      def self.exists?
        true
      end

      def id
        4
      end
    end
    page = page_class.new
    parent = Struct.new(:recordable).new(page)
    child = Struct.new(:parent_recording).new(parent)
    event = Struct.new(:recording).new(child)

    assert source_for([]).indexable_event?(event)
  end

  def test_entries_walk_in_batches_and_skip_a_blank_url
    first = Recordable.new(id: 1, indexable_url: "/one", title: "One", publish_at: nil)
    blank = Recordable.new(id: 2, indexable_url: nil, title: "Blank", publish_at: nil)
    entries = []
    source = source_for(entries)
    relation = BatchingRelation.new([first, blank])
    type = fake_type(relation)

    RecordingStudioSitemaps.configuration.stub(:public_base_url, "https://site.test") do
      source.stub(:indexable_types, [type]) do
        source.stub(:recordings_for, {}) do
          RecordingStudio.stub(:recordable_type_label, "Page") do
            source.call
          end
        end
      end
    end

    assert_equal ["One"], entries.map(&:title)
  end

  private

  def collect(recordable, recording)
    entries = []
    source = source_for(entries)
    type = fake_type(BatchingRelation.new([recordable]))

    RecordingStudioSitemaps.configuration.stub(:public_base_url, "https://site.test") do
      source.stub(:indexable_types, [type]) do
        source.stub(:recordings_for, { recordable.id => recording }) do
          RecordingStudio.stub(:recordable_type_label, "Page") { source.call }
        end
      end
    end
    entries
  end

  def source_for(entries)
    sink = RecordingStudioSitemaps::BatchSink.new { |batch| entries.concat(batch) }
    RecordingStudioSitemaps::Sources::Publishable.new(sink)
  end

  def fake_type(relation)
    type = Class.new
    type.define_singleton_method(:name) { "Page" }
    type.define_singleton_method(:indexable) { relation }
    type
  end
end
