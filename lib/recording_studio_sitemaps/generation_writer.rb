# frozen_string_literal: true

module RecordingStudioSitemaps
  module GenerationWriter
    module_function

    def success(source:, url_count:, xml:)
      GenerationLog.create!(
        built_at: Time.current,
        status: GenerationLog::SUCCESS,
        url_count: url_count,
        xml: xml,
        source: source.to_s
      )
    end

    def error(source:, error:)
      log_error(error)
      GenerationLog.create!(
        built_at: Time.current,
        status: GenerationLog::ERROR,
        url_count: 0,
        error_message: "Failed",
        source: source.to_s
      )
    end

    def log_error(error)
      Log.error(
        "[recording_studio_sitemaps] sitemap rebuild failed: #{error.class}: #{error.message}\n" \
        "#{Array(error.backtrace).first(20).join("\n")}"
      )
    end
  end
end
