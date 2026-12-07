# frozen_string_literal: true

require "test_helper"

class StoredUrlsetTest < Minitest::Test
  def test_blank_or_open_xml_is_not_patchable
    refute RecordingStudioSitemaps::StoredUrlset.patchable?(nil)
    refute RecordingStudioSitemaps::StoredUrlset.patchable?("")
    refute RecordingStudioSitemaps::StoredUrlset.patchable?("<urlset>")
    refute RecordingStudioSitemaps::StoredUrlset.patchable?("<urlset></urlset>")
    refute RecordingStudioSitemaps::StoredUrlset.patchable?("not xml")
    assert RecordingStudioSitemaps::StoredUrlset.patchable?(xml_for(%w[/a]))
  end

  def test_initialize_rejects_xml_that_is_not_a_closed_urlset
    error = assert_raises(ArgumentError) { RecordingStudioSitemaps::StoredUrlset.new("") }

    assert_equal "not a closed urlset", error.message
  end

  def test_upsert_replaces_one_loc_and_leaves_the_rest
    urlset = RecordingStudioSitemaps::StoredUrlset.new(xml_for(%w[/a /b /c]))
    urlset.upsert(entry("https://example.test/b", lastmod: Time.utc(2026, 9, 1)))

    assert_equal 3, urlset.url_count
    assert urlset.include?("https://example.test/a")
    assert urlset.include?("https://example.test/c")
    assert_includes urlset.to_s, "<lastmod>2026-09-01T00:00:00Z</lastmod>"
    b_block = urlset.to_s.scan(%r{<url>.*?</url>}m).find { |block| block.include?("/b") }
    refute_includes b_block, "2026-08-21"
  end

  def test_remove_drops_only_that_loc
    urlset = RecordingStudioSitemaps::StoredUrlset.new(xml_for(%w[/a /b /c]))
    urlset.remove("https://example.test/b")

    assert_equal 2, urlset.url_count
    refute urlset.include?("https://example.test/b")
    assert urlset.include?("https://example.test/a")
    assert urlset.include?("https://example.test/c")
  end

  def test_upsert_also_removes_a_previous_loc
    urlset = RecordingStudioSitemaps::StoredUrlset.new(xml_for(%w[/old /keep]))
    urlset.upsert(entry("https://example.test/new"), also_remove: ["https://example.test/old"])

    assert_equal 2, urlset.url_count
    refute urlset.include?("https://example.test/old")
    assert urlset.include?("https://example.test/new")
    assert urlset.include?("https://example.test/keep")
  end

  private

  def entry(loc, lastmod: nil)
    RecordingStudioSitemaps::Entry.new(loc: loc, lastmod: lastmod)
  end

  def xml_for(paths)
    RecordingStudioSitemaps::XmlBuilder.build(
      paths.map { |path| { loc: "https://example.test#{path}", lastmod: Time.utc(2026, 8, 21) } }
    )
  end
end
