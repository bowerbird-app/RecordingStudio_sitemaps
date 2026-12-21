===============================================================================

RecordingStudioSitemaps has been installed.

Public sitemap: /sitemap.xml
Engine rebuild: POST /recording_studio_sitemaps/rebuild
Operations API rebuild: POST /recording_studio_api/apis/operations/v1/sitemaps/rebuild (when Recording Studio API is loaded)
Operations API reads: GET sitemaps/exclusions, GET sitemaps/build_history, GET sitemaps/coverage

Next:
1. Set public_base_url in config/initializers/recording_studio_sitemaps.rb
2. Run bin/rails generate recording_studio_sitemaps:migrations && bin/rails db:migrate
3. Enable Publishable on the types that should appear
4. Enable `section :sitemaps` on your admin root and grant Accessible access
5. Rebuild Tailwind if you use it

===============================================================================
