# frozen_string_literal: true

require "cgi"

module RecordingStudioSitemaps
  # The last successful generation log stores one urlset blob. Publish patches
  # a single loc in that blob instead of walking every source again.
  class StoredUrlset
    URLSET_CLOSE = "</urlset>"

    def initialize(xml)
      @xml = xml.to_s
      @xml = XmlBuilder.build([]) unless urlset?
    end

    def upsert(entry, also_remove: [])
      Array(also_remove).each { |loc| remove(loc) }
      remove(entry.loc)
      fragment = XmlBuilder.fragment(entry)
      insert(fragment) if fragment.present?
      self
    end

    def remove(loc)
      return self if loc.blank?

      @xml.gsub!(url_block_for(loc), "")
      self
    end

    def include?(loc)
      return false if loc.blank?

      @xml.include?("<loc>#{CGI.escapeHTML(loc.to_s)}</loc>")
    end

    def url_count
      @xml.scan("<url>").size
    end

    def to_s
      @xml
    end

    private

    def urlset?
      @xml.include?("<urlset") && @xml.include?(URLSET_CLOSE)
    end

    def insert(fragment)
      @xml.sub!(URLSET_CLOSE, "#{fragment}#{URLSET_CLOSE}")
    end

    def url_block_for(loc)
      escaped = Regexp.escape(CGI.escapeHTML(loc.to_s))
      %r{  <url>\s*(?:<[^>]+>[^<]*</[^>]+>\s*)*<loc>#{escaped}</loc>\s*(?:<[^>]+>[^<]*</[^>]+>\s*)*</url>\s*}m
    end
  end
end
