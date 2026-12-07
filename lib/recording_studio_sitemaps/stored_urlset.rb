# frozen_string_literal: true

require "cgi"

module RecordingStudioSitemaps
  class StoredUrlset
    URLSET_CLOSE = "</urlset>"

    def self.patchable?(xml)
      text = xml.to_s
      text.include?("<?xml") &&
        text.include?("<urlset") &&
        text.include?("http://www.sitemaps.org/schemas/sitemap/0.9") &&
        text.include?(URLSET_CLOSE)
    end

    def initialize(xml)
      raise ArgumentError, "not a closed urlset" unless self.class.patchable?(xml)

      @xml = xml.to_s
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

    def insert(fragment)
      @xml.sub!(URLSET_CLOSE, "#{fragment}#{URLSET_CLOSE}")
    end

    def url_block_for(loc)
      escaped = Regexp.escape(CGI.escapeHTML(loc.to_s))
      %r{  <url>\s*(?:<[^>]+>[^<]*</[^>]+>\s*)*<loc>#{escaped}</loc>\s*(?:<[^>]+>[^<]*</[^>]+>\s*)*</url>\s*}m
    end
  end
end
