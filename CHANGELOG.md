# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.16.0] - 2026-12-31

### Changed
- Development and dummy Gemfiles pin Recording Studio `~> 7.8` (`v7.17.0`), Flatpack `~> 0.5` (`v0.5.42`), Accessible `~> 0.71` (`v0.71.0`), Admin `~> 2.20` (`v2.35.0`), API `~> 1.21` (`v1.34.0`), Icons `~> 0.6` (`v0.6.0`), Logs `~> 0.10` (`v0.10.0`), Metrics `~> 0.12` (`v0.12.0`), Moveable `~> 6.1` (`v6.2.0`), Publishable `~> 1.5` (`v1.19.0`), and Trashable `~> 1.3` (`v1.4.0`). Root and dummy also pin Orderable `~> 0.13` (`v0.13.0`) and Cache `~> 0.11` (`v0.11.0`). The dummy also pins Root Switchable `~> 0.23` (`v0.23.0`). Gemspec runtime floors are unchanged, so this gem's runtime dependencies do not change. These pins are development and test dependencies.
- Dummy API config sets `root_type` to `Workspace` (operations API `AdminRoot`) and drops `api_management_authorization_required`. Dummy Admin drops `root_section` and adds `AdminHomeWidget` with Orderable on the admin root.
- Security: lockfile-only dependency updates (root: `debug` 1.11.0 → 1.13.3, `nokogiri` 1.19.7 → 1.20.0, `puma` 8.1.4 → 8.2.1, `rdoc` 6.16.1 → 8.2.0, `simplecov` 0.22.0 → 1.3.3; dummy: `bootsnap` 1.19.0 → 1.27.1, `debug` 1.11.0 → 1.13.3, `kamal` 2.9.0 → 2.13.0, `net-ssh` 7.3.10 → 7.3.11, `nokogiri` 1.19.7 → 1.20.0, `puma` 8.1.4 → 8.2.1, `rdoc` 8.0.0 → 8.2.0).

### Upgrade notes
- Bump to `0.16.0`. No Sitemaps migration. Gemspec runtime floors stay the same. Hosts that load Admin `2.34` or newer pin Orderable `v0.13.0`, add `AdminHomeWidget`, and run the Orderable and Trashable migrations. Hosts on API `1.26` or newer set `config.root_type` and drop `api_management_authorization_required`. See `UPGRADING.md`.

## [0.15.1] - 2026-12-21

### Changed
- Operations `sitemaps.exclusions` and `sitemaps.build_history` declare `input_contract` on `RecordingStudioApi.register_endpoint`. Exclusions accept optional integer `limit` and `offset`. Build history accepts optional string `from` and `to`, plus optional integer `limit` and `offset`. Rebuild and coverage stay without an input contract. Dummy Recording Studio API stays `v1.21.2`, which already accepts `input_contract:`.

### Upgrade notes
- Bump to `0.15.1`. No Sitemaps migration. Hosts that load Recording Studio API `1.21.2` or newer get the two contracts after upgrade. Query strings for those two GETs are validated and coerced. An unknown query key, or a `limit` or `offset` that is not a whole number, is rejected. See `UPGRADING.md`.

## [0.15.0] - 2026-12-21

### Added
- Operations read endpoints, registered with `api: :operations` only: `GET sitemaps/exclusions`, `GET sitemaps/build_history`, and `GET sitemaps/coverage`. Same AdminRoot `:view` gate as rebuild. A foreign root is 404. Exclusions return withheld `Exclusions.items` (`title`, `loc`, `filter_name`, `reason`, `detail`) with `limit`/`offset` and `total`. Build history returns generation logs newest first without `xml`, with `from`/`to` and `limit`/`offset`. Coverage returns `Coverage.snapshot`.
- Optional `RecordingStudioSitemaps::McpCopy`. When Recording Studio MCP is loaded, it registers named tools for `sitemaps.rebuild`, `sitemaps.exclusions`, `sitemaps.build_history`, and `sitemaps.coverage`. `McpCopy.tool_names(api: :operations)` also lists the three last-build metrics. This gem does not depend on `recording_studio_mcp` or `recording_studio_api`.

### Security
- Root and dummy lockfiles update `action_text-trix` to `2.1.21` (`GHSA-9r93-g3mq-3hqw`, `GHSA-gvfx-pgvh-w672`; fixed in `2.1.20`), `crass` to `1.0.10` (`GHSA-cpc4-vxpc-8mf7`, `GHSA-r354-rvfx-wqvc`; fixed in `1.0.10`), and `websocket-driver` to `0.9.2` (`CVE-2026-144293`, `CVE-2026-144294`; fixed in `0.9.2`).

### Upgrade notes
- Bump to `0.15.0`. No Sitemaps migration. Hosts that already load Recording Studio API and an `:operations` named API get the three GET routes after upgrade. Hosts that also load Recording Studio MCP get the named tools after `McpCopy.register!`. Public API clients cannot call these routes. A host lockfile that still resolves action_text-trix `2.1.19`, crass `1.0.8`, or websocket-driver `0.9.1` should take the patched versions. See `UPGRADING.md`.

## [0.14.0] - 2026-12-07

### Changed
- Publish and unpublish patch one loc on the last successful closed urlset. Concurrent patches take `pg_advisory_xact_lock` and then read `latest_successful`. A missing or unclosed blob falls back to `rebuild!`. Patch runs in a savepoint (`requires_new: true`) so a Postgres error cannot abort Core `record!`.
- Failed write log text is `sitemap write failed` (was `sitemap rebuild failed`).
- Admin Rebuild and the operations API still call `RecordingStudioSitemaps.rebuild!`, which walks every source. The Publishable source still uses `AbsoluteUrl(recordable.indexable_url)` for `loc`. Recordings load through `Recording.kept` per batch.
- Extra registered sources and other pages' `lastmod` refresh only on `rebuild!`. Each publish writes a generation-log row. A failed patch shows `Failed` in Admin; `/sitemap.xml` keeps the last good blob.

### Security
- Dummy lockfile updates `image_processing` to `2.3.1` (`GHSA-jm85-wxjw-3vv5` operation dispatch, `GHSA-v99p-m5vm-fqqc` MiniMagick option names). Root and dummy lockfiles update rack to `3.2.9` (`CVE-2026-142590`, `CVE-2026-142594`, `GHSA-58mf-c3jj-277p` multipart parser issues; fixed in `3.2.9`).

### Upgrade notes
- Bump to `0.14.0`. No Sitemaps migration. No new config. Hosts do not need ActiveJob for publish. `RecordingStudioSitemaps.rebuild!` still walks every source; publish no longer calls it when a closed urlset exists. A host lockfile that still resolves rack `3.2.8` or image_processing `1.14.0` should take the patched versions. See `UPGRADING.md`.

## [0.13.2] - 2026-12-01

### Changed
- Admin Last build is a whole number of minutes (under an hour), hours (under a day), or days. The number is floored. Under a minute it is 0. The unit is `metadata[:unit_label]` (`minute`, `hour`, or `day`, plural otherwise), which Admin shows as a tooltip on the number. The section subtitle includes that unit and the absolute time (`3 hours ago, at 21 Aug 2026, 15:30`). A failed build still says `Last build failed`. Before the first build the value is `-` and there is no unit label.

### Upgrade notes
- Bump to `0.13.2`. No Sitemaps migration. `Admin.last_build_value` is an Integer, or `-` when nothing has been written. Read the unit from `Admin.last_build_metadata` (`:unit_label`). The section subtitle includes that unit and the absolute time. See `UPGRADING.md`.

## [0.13.1] - 2026-12-01

### Security
- Development and dummy lockfiles update puma to `8.1.4` (`GHSA-4v6q-hvv7-49h9` memory exhaustion on SSL connections, `GHSA-rhww-p99c-hgj9` JRuby header path/query bypass; both fixed in `8.1.2`) and websocket-driver to `0.9.1` (`GHSA-pf93-24xc-xgxc` crafted client message corruption and denial of service). websocket-driver `0.9.1` requires websocket-extensions `0.3.0`.
- The dummy lockfile updates net-ssh to `7.3.10` (`GHSA-hjwv-j52r-xcg7` revoked known_hosts keys treated as valid, fixed in `7.3.9`; `GHSA-qcf4-j55x-72hv` HTTPS proxy TLS verification off by default, fixed in `7.3.10`). Kamal pins net-ssh `~> 7.3`, and the root lockfile does not include net-ssh.
- The dummy lockfile updates Brakeman to `8.1.1`. `bin/brakeman` passes `--ensure-latest`, and `8.1.0` exited 5 because `8.1.1` was current. Brakeman `8.1.1` then warns that Ruby `3.3.12` is in the vulnerable range for the 18 Nov 2026 regexp and string flaws (Brakeman cites `CVE-2026-132825`). Root and dummy `.ruby-version` are now `3.3.14`, the patched 3.3 release. After that pin the scan reports no warnings.

### Upgrade notes
- Bump to `0.13.1`. No Sitemaps migration. Gemspec runtime floors stay `>= 3.3.0` and the other floors are unchanged. Development and dummy Ruby pins move to `3.3.14`. These gem updates are development and dummy lockfiles. A host lockfile that still resolves puma `8.1.1`, net-ssh `7.3.8`, or websocket-driver `0.8.2`, or a host still on Ruby `3.3.13` or older, should take the patched versions. See `UPGRADING.md`.

## [0.13.0] - 2026-11-19

### Changed
- Development and dummy Gemfiles pin Recording Studio `~> 7.8` (`v7.8.0`), Flatpack `~> 0.2` (`v0.2.0`), Accessible `~> 0.58` (`v0.58.0`), Admin `~> 2.20` (`v2.20.0`), API `~> 1.21` (`v1.21.2`), Icons `~> 0.5` (`v0.5.0`), Logs `~> 0.9` (`v0.9.0`), Metrics `~> 0.10` (`v0.10.0`), Moveable `~> 6.1` (`v6.1.0`), Publishable `~> 1.5` (`v1.5.0`), and Trashable `~> 1.3` (`v1.3.0`). The dummy also pins Cache `~> 0.8` (`v0.8.0`) and Root Switchable `~> 0.17` (`v0.17.0`). Gemspec runtime floors are unchanged. The dummy drops the `flat_pack/heroicons` importmap pin and the `flat-pack--icon` controller registration. The dummy adds `config/recording_studio_api.yml` and API's owner-columns migration so API 1.21 can boot.
- Operations rebuild registers `required_role: :view` on `POST sitemaps/rebuild`. API 1.21 defaults an unscoped non-GET endpoint to `:edit`, which returned 403 for a view key.

### Upgrade notes
- Bump to `0.13.0`. No Sitemaps migration. Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not.
- flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual `flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration.
- See `UPGRADING.md`.

## [0.12.0] - 2026-11-16

### Changed
- Recording Studio family runtime dependencies keep their tested floors and cap below the next major. Core stays `>= 7.0`, `< 8.0`. Accessible is `>= 0.44.0`, `< 2.0`. Admin is `>= 2.16.0`, `< 3.0`. Metrics is `>= 0.9.0`, `< 2.0`. Publishable is `>= 0.18.1`, `< 2.0`. Rails and Flatpack constraints are unchanged. Root and dummy lockfiles record the new gemspec requirements. Git pins are unchanged.

### Upgrade notes
- Bump to `0.12.0`. No Sitemaps migration. Accessible, Metrics, and Publishable may be 1.x. Admin may be any 2.x at or above `2.16.0`. Core stays below 8. See `UPGRADING.md`.

## [0.11.1] - 2026-11-15

### Changed
- Requires Publishable `>= 0.18.1`, `< 1.0`. Publishable `0.18.1` requires Recording Studio API `>= 0.24`, `< 1.0` and Flatpack `>= 0.1.341`.
- Dummy and development Gemfiles pin Publishable `v0.18.1`, API `v0.24.0`, and Moveable `v5.0.0`. Other kit pins stay on the `0.11.0` tags. Flatpack stays `v0.1.357`, which already meets the new floor.

### Removed
- The dummy `recording_studio_trashable_kept_sql` bridge. API `0.24` no longer calls that method.

### Upgrade notes
- Bump to `0.11.1`. No Sitemaps migration. Install Publishable `0.18.1` or newer, below 1. Install API `0.24.0` or newer, below 1, and Moveable `5.0` or newer, below 6. Drop any host copy of the `recording_studio_trashable_kept_sql` stand-in. See `UPGRADING.md`.

## [0.11.0] - 2026-11-15

### Changed
- Requires Recording Studio `>= 7.0`, `< 8.0`. Accessible is `>= 0.44.0`, `< 1.0`. Admin is `>= 2.16.0`. Metrics is `>= 0.9.0`, `< 1.0`. Publishable is `>= 0.18.0`, `< 1.0` (the first release that allows core 7).
- Dummy and development Gemfiles pin Recording Studio `v7.0.0`, Accessible `v0.44.0`, Admin `v2.16.0`, Publishable `v0.18.0`, Trashable `v0.17.0`, Logs `v0.8.0`, and Metrics `v0.9.0`. The dummy also pins Root Switchable `v0.16.0`. Moveable stays `v4.1.1` because Publishable `0.18` requires API `~> 0.23`, and that API release requires Moveable `~> 4.0`. Cache stays `v0.6.3`. API stays `v0.23.0`. FlatPack stays `v0.1.357`. Icons stay `v0.2.1`.
- Dummy seeds and tests create roots with `RecordingStudio.create_root_recording!`. `root_recording_for` stays a lookup. The dummy initializer sets `config.authorize_write` and no longer sets `allow_unauthorized_writes`. Operations rebuild authorization reads Admin `access_recording_resolver` only. Admin `2.16` removed `site_admin_recording_resolver`. The dummy Accessible config sets `admin_root_resolver` so site-wide admin screens resolve. The dummy bridges `recording_studio_trashable_kept_sql` to `RecordingStudio.kept_sql` because API `0.23` still calls the method Trashable `0.17` removed.
- Dummy schema stores `root_recording_id` on events and uses core's single-child index for Publishable.

### Upgrade notes
- Bump to `0.11.0`. No Sitemaps migration. Install Recording Studio 7.0 or newer, below 8, plus the runtime floors above. Create roots with `create_root_recording!(recordable, actor:)`. Set `config.authorize_write`. Copy core's event `root_recording_id` migration and Publishable 0.18's child-index swap, then run `bin/rails generate recording_studio:single_child_index`. See `UPGRADING.md`.

## [0.10.0] - 2026-11-14

### Added
- `RecordingStudioSitemaps.register_source` and `register_filter`. Sources offer entries in batches. Every filter sees every entry. The first veto drops it.
- Built-in checks drop a blank or non-absolute loc, and a loc whose host is not `public_base_url`.
- Entries may set `changefreq` and `priority`. Admin reads `title`, `type`, and `recording`.
- The Publishable walk is the default `:publishable` source. Hosts can unregister or replace it.

### Changed
- Rebuild streams batches into one urlset. A source that raises does not publish a partial sitemap. `/sitemap.xml` keeps the last successful log. A filter that raises drops that entry and the rebuild continues.
- Admin Coverage is included over offered. Missing names the filter and the reason. It no longer compares published pages with Publishable's indexable scope.

### Upgrade notes
- Bump to `0.10.0`. No Sitemaps migration. Hosts that only use Publishable indexable pages keep working. Register filters and extra sources from an initializer. `UrlSet` is gone. `Coverage::Snapshot#published` is now `#offered`. `Exclusions` reports filter withholdings, not noindex or trash reasons. See `UPGRADING.md`.

## [0.9.0] - 2026-11-12

### Added
- Operations API rebuild: `POST /recording_studio_api/apis/operations/v1/sitemaps/rebuild`. Thin wrapper over `RecordingStudioSitemaps.rebuild!(source: :api)`. Registers with `RecordingStudioApi.register_endpoint` when that constant is present. No gemspec dependency on `recording_studio_api`. Last-build metrics are unchanged.

### Upgrade notes
- Bump to `0.9.0`. No Sitemaps migration. Hosts that already load Recording Studio API and an `:operations` named API get the rebuild route after upgrade. Gate is Accessible `:view` on AdminRoot (`Api::Access.can_view?`), matching Admin Rebuild HTML. Dummy pins Recording Studio API `v0.21.3` for HTTP coverage. Gemspec floors are unchanged.

## [0.8.0] - 2026-11-05

### Changed
- Admin Rebuild is POST-only (`POST /recording_studio_sitemaps/rebuild`) with CSRF. GET rebuild is gone. Dummy Admin registers Rebuild as a POST PageNav action.
- Public `/sitemap.xml` serves the last successful generation log. With no successful log it returns an empty urlset and sets `Cache-Control`. It does not rebuild on miss.
- Failed rebuilds store `Failed` on the generation log and show `Failed` in Build history. Exception text stays in the server log.
- Dummy leftover `application_layout` and the unused engine `layout "application"` are gone. Core floor stays `recording_studio >= 6.3.0`.
- Dev kit pins: FlatPack `v0.1.341`, Accessible `v0.24.1`, Metrics `v0.7.2`, Logs `v0.7.3`, Trashable `v0.12.2`, Cache `v0.6.2`, Root Switchable `v0.11.5`. Admin stays `v2.8.0`.
- Lockfile security refresh: Rails `8.1.4.1`, rack `>= 3.2.8`, nokogiri `>= 1.19.5`, loofah, rails-html-sanitizer `>= 1.7.2`.

### Removed
- `docs/gem_template/` leftover template docs.

### Upgrade notes
- Bump to `0.8.0`. No Sitemaps migration. Point Rebuild at `POST /recording_studio_sitemaps/rebuild` (CSRF token required). Do not GET that path. Hosts that copy Admin’s default section heading should register Rebuild as a POST PageNav action the way the dummy does — Admin 2.8 section `link` has no `method:`. `/sitemap.xml` no longer rebuilds on a cache miss; run Rebuild (or a publish hook) first. Failed Admin rows stay `Failed`; check logs for the exception. Pin the dummy kit tags above. Gemspec floors are unchanged. Do not pin `view_component`. Do not pin Admin `v2.9.0`.

## [0.7.0] - 2026-11-03

### Changed
- Index size and Build history charts rely on Admin 2.8 / FlatPack `integer_ticks` for whole-number y labels. Chart options no longer send a hand-built integer `yaxis`. The dummy host no longer re-pins `apexcharts` to `recording_studio_sitemaps/apexcharts.js`, and it no longer copies Admin’s `_widget.html.erb`.
- `recording_studio_sitemaps/apexcharts.js` is still shipped and **deprecated**. New hosts should not pin it.

### Removed
- `RecordingStudioSitemaps::Admin::ChartOptions.integer_page_yaxis`. Hosts should leave y-axis ticks to Admin / FlatPack `integer_ticks` on the chart.
- `logs:` and `range:` on `RecordingStudioSitemaps::Admin.index_size_chart_options`. Those options only sized the old integer y-axis from generation logs. Hosts that still filter the series should pass `logs:` and `range:` to `RecordingStudioSitemaps::Admin.index_size_series` (or `index_size_points`) instead.

### Upgrade notes
- Bump to `0.7.0`. No Sitemaps migration. Stop calling `ChartOptions.integer_page_yaxis` and stop passing `logs:` / `range:` into `Admin.index_size_chart_options`. Use Admin / FlatPack `integer_ticks` for whole-number page-count labels, and `Admin.index_size_series(logs:, range:)` (or `index_size_points`) for the filtered series. Remove any host importmap pin of `apexcharts` to `recording_studio_sitemaps/apexcharts.js`. Use FlatPack’s ApexCharts pin. Admin already passes `integer_ticks: true` for integer page-count series. Keep the wrapper file only if an existing pin still points at it.

## [0.6.0] - 2026-10-30

### Changed
- Runtime `recording_studio` is `>= 6.3.0`. Dummy and root Gemfiles pin GitHub tag `v6.3.0`.
- Runtime `recording_studio_admin` is `>= 2.8.0` (dummy and root pin GitHub tag `v2.8.0`). Build history uses Admin’s DateRangeInput hash preset (`key: :last_30_days`, `days: 31`). The DateRangeInput prepend module is gone (`install_date_range_last_30_days!`, its require, and `admin/date_range_last_30_days.rb`).
- Runtime `flat_pack` is `>= 0.1.331`. Dummy and root Gemfiles pin GitHub tag `v0.1.331`.
- Co-pins Bundler needs next to that kit: Accessible `v0.23.1` (`>= 0.23.1`), Metrics `v0.7.0` (`>= 0.7.0, < 1.0`), Trashable `v0.12.0`, Logs `v0.7.1` (Admin 2.8 runtime). Publishable dummy/root pin is `v0.13.0` (`>= 0.13.0`) because 0.8.0 still requires core 4.x. Dummy Root Switchable pin is `v0.11.0` because 0.10.0 still requires core 4.x. Dummy Cache pin is `v0.6.0` because `v0.5.0` still requires core 4.x.

### Upgrade notes
- Bump to `0.6.0`. No Sitemaps migration. Pin Recording Studio `v6.3.0` (`>= 6.3.0`), Admin `v2.8.0` (`>= 2.8.0`), and FlatPack `v0.1.331` (`>= 0.1.331`). Also pin Accessible `v0.23.1`, Metrics `v0.7.0`, Trashable `v0.12.0`, Logs `v0.7.1`, and Publishable `v0.13.0`. Reload host JavaScript so the date picker has `last_30_days`. Do not rebuild Tailwind. Hosts that prepended DateRangeInput via `install_date_range_last_30_days!` can drop that module, its require, and `admin/date_range_last_30_days.rb`. Dummy chrome follows core 6 (`recording_studio_layout`, `content_for :title`, `flat_pack_page_nav`).

## [0.5.3] - 2026-10-29

### Changed
- Dummy default layout uses FlatPack PageNav's native API (`with_back`, `with_close`, `with_item`). The dummy kwargs shim (`recording_studio_page_nav_kwargs.rb`) is gone.
- Dummy and root (dev) Gemfile FlatPack pin is GitHub tag `v0.1.329` (was `v0.1.207`) so Bundler resolves `view_component >= 4.14` (GHSA-8qw7-6phv-7q6p). No separate `view_component` pin. Gemspec stays `flat_pack ~> 0.1.129`; this gem ships no PageNav views.
- Dummy Admin pin is GitHub tag `v2.4.0` (was `v2.3.0`) so Admin cards render on FlatPack `v0.1.329`. Dummy widget override uses Card `border: :strong` instead of `style: :outlined`.
- Dummy Root Switchable pin is GitHub tag `v0.10.0` (was `v0.9.0`; needs Recording Studio `~> 4.1` and FlatPack `>= 0.1.304`). Recording Studio stays `v4.7.0`. Accessible stays `v0.18.0`. Metrics, Cache, Trashable, and Publishable stay main's pins.
- Lockfile-only: `crass` `1.0.8` and dummy `net-ssh` `7.3.8` (advisory-patched). No Gemfile or gemspec change.
- SimpleCov HTML/JSON under `coverage/` and `test/dummy/coverage/` is no longer tracked.
- Docs: README Metrics constraint matches gemspec `< 1.0`. UPGRADING covers `0.5.3`. Dummy pin text in UPDATE_SUMMARY and MIGRATION_NOTES matches the dummy Gemfile.

### Upgrade notes
- Bump to `0.5.3`. No migration. No gemspec change. Dummy and the root Gemfile pin FlatPack at `v0.1.329`. Dummy tests this kit: Recording Studio `v4.7.0`, Accessible `v0.18.0`, Admin `v2.4.0`, Root Switchable `v0.10.0`. Hosts that copy the dummy kit should move those tags. Hosts already on `flat_pack ~> 0.1.129` need nothing unless they still call the old PageNav keywords (`anchor_url` / `back_url` / `anchor_href` / `secondary_anchor_href`) or Card `style: :outlined`.

## [0.5.2] - 2026-10-22

### Changed
- Runtime dependency `recording_studio_metrics` ceiling lifted to `< 1.0` (was `< 0.6`). (CI tested with Metrics 0.5.0). No code change.
- Pin Ruby at `3.3.12` (was `3.3.6`) so GitHub runners can install the patch.

### Upgrade notes
- Bump to `0.5.2`. No migration. No code change. Hosts on Metrics `0.3.x` through `0.5.x` stay valid.

## [0.5.1] - 2026-10-20

### Changed
- Runtime dependency `recording_studio_metrics` is `>= 0.3, < 0.6` (was `~> 0.3`). Dummy kit pin is GitHub tag `v0.5.0`.

### Upgrade notes
- Bump to `0.5.1`. No migration. Hosts on Metrics `0.3.x` stay valid. Hosts moving to Metrics `0.5.x` can use tag `v0.5.0`. Metrics `0.5` `chart_series` points are `{ x:, y: }` hashes; this gem already emits that shape for Index size.

## [0.5.0] - 2026-10-19

### Added
- Admin Sitemaps section widget `widgets.sitemaps.last_build` shows how long ago the newest sitemap write was (`3 hours ago`). The value comes from `RecordingStudioMetrics` `sitemaps.last_build_age`, which is seconds since `GenerationLog.built_at`. The card links to Build history. Empty before the first build.

### Upgrade notes
- Bump to `0.5.0`. No migration. No new gem. Hosts that already expose `sitemaps.*` operations metrics get the widget on the Sitemaps section.

## [0.4.0] - 2026-10-14

### Added
- Operations metrics for the most recent sitemap build (`GenerationLog`, newest `built_at`):
  - `sitemaps.last_build_status` (breakdown): one row keyed `success` or `error`.
  - `sitemaps.last_build_age` (scalar, unit `seconds`): seconds since that build.
  - `sitemaps.last_build_url_count` (scalar, unit `count`): pages in that build (0 when it failed).
  - Each is empty before the first build. Site-wide, exposed to `:operations`, and gated by AdminRoot `:view` (`RecordingStudioSitemaps::Api::Access.can_view?`), the same as the Build history screen. Not cached, so age is current.
  - Point-in-time values: no `from` / `to` / `interval`, no `group_by` (one build), and no filters (Build history only filters by date).

### Changed
- New runtime dependency `recording_studio_metrics` `~> 0.3` (GitHub tag `v0.3.1`); the dev Gemfile no longer loads it with `require: false`.

### Upgrade notes
- Bump to `0.4.0`. No migration. Pin `recording_studio_metrics` to tag `v0.3.1` and call `RecordingStudioMetrics::Api.register!(api: :operations)` once in the host.

## [0.3.0] - 2026-10-13

i18n WAVE 2: translate non-view rebuild flashes through Rails I18n. Translation-only — English output stays byte-identical to main when hosts leave defaults alone. Admin DSL values (titles, link text, chart titles, column titles, subtitles, widget title/info/link_label) stay main's English string literals. Public Admin helpers (`last_build_line`, `coverage_info`, `findable_items`, `missing_items`, `index_size_series`), `Exclusions` reason strings, Admin table cell values (`Ok` / `Failed`), and persisted generation-log error messages stay main's English literals.

### Added
- English Rails I18n keys under `recording_studio.sitemaps.flashes` for rebuild success and failure alerts.
- `Copy.t` helper that looks up `recording_studio.sitemaps.*` keys. English comes only from `config/locales/en.yml` (no English `default:` on call sites).
- Host English override coverage: test-only fixture `test/dummy/test/locales/sitemaps_host_override.en.yml` plus a real-page assert on the rebuild success flash.
- Always-loaded boot-order guard `test/dummy/config/locales/recording_studio_sitemaps_boot_override.en.yml` for the rarely shown `flashes.rebuild_failed` key, with a real failed-rebuild flash assert (file present, `I18n.t` returns HOST, `I18n.load_path` untouched, main English absent).
- Locale regression: every translated flash call site must use `Copy.t` (not an English notice/alert literal); every `lib/**/*.rb` file must not mention `i18n.load_path` / `I18n.load_path`; gem `lib/` / `app/` call sites must not pass English `default:` to `Copy.t` / `t(`; gem `config/locales/*.yml` ships only real product keys (no HOST / probe / test-only keys — those stay under `test/dummy`).

### Changed
- Dummy and root GitHub pin for Recording Studio is `v4.2.2`
- Gemspec `recording_studio_accessible` constraint is `~> 0.11` (GitHub tag `v0.11.1`)
- Gemspec `recording_studio_publishable` constraint is `~> 0.4` (GitHub tag `v0.4.2`)
- Dummy Admin GitHub tag is `v2.0.4`; dummy Root Switchable is `v0.5.3`
- Dummy Accessible schema uses string roles, `depends_on_recording_id`, and the access invitations table. Grants go through `bootstrap_owner_access!` / `grant_access`
- Rebuild controller flashes resolve through `Copy.t` (keys in `en.yml`).

### Upgrade notes
- Accessible requirement is `~> 0.11`. Example GitHub tag is `v0.11.1`. Hosts on Accessible `0.9.x` or older need Accessible's 0.8–0.11 migrations (depends-on recording, invitations, role integer → string) and must grant via Accessible services, not by writing `RecordingStudio::Access` rows.
- Publishable requirement is `~> 0.4`. Example GitHub tag is `v0.4.2`.
- Admin example GitHub tag is `v2.0.4` (`~> 2.0` is unchanged). Dummy Root Switchable example tag is `v0.5.3`.
- Install Sitemaps `0.3.0`. No migration.
- English hosts need no change. Copy new `recording_studio.sitemaps.flashes.*` keys into host locale files when translating. English is only in `config/locales/en.yml`; call sites do not pass English `default:`.
- Hosts override by defining the same nested keys in their own `config/locales`. The engine does not add an explicit `i18n.load_path` initializer.
- Admin DSL values stay main's English literals (not callables, no admin locale keys).
- Public helpers `Admin.last_build_line`, `coverage_info`, `findable_items`, `missing_items`, and `index_size_series` still return main's English literals. Exclusion reason strings stay English.

## [0.2.3] - 2026-09-16

Dependency pins for Accessible and Publishable.

### Changed
- Gemspec `recording_studio_accessible` constraint is `~> 0.9`
- Gemspec `recording_studio_publishable` constraint is `~> 0.2.0`
- Root and dummy GitHub tags are Accessible `v0.9.1` and Publishable `v0.2.1`
- Dummy `recording_studio_accesses` includes `depends_on_recording_id`

### Upgrade notes
- Accessible requirement is `~> 0.9`. Example GitHub tag is `v0.9.1`.
- Publishable requirement is `~> 0.2.0`. Example GitHub tag is `v0.2.1`. The hard pin `= 0.2.0` is gone.
- Hosts on Accessible `0.7.x` or older need the Accessible `depends_on_recording_id` migration. Sitemaps adds no new engine migration.

## [0.2.2] - 2026-09-03

Cloud Agent Builds fetch Cursor skills at install. Product is unchanged.

### Added
- `.cursor/environment.json`, `.cursor/install.sh`, `.cursor/fetch-skills.sh`, and `.cursor/start.sh` so Cloud Agent Builds provision a cold image, skip warm provision, and always fetch the skill pack last
- Gitignore for `.cursor/skills/` and `.cursor/rules/` so the fetched pack is not vendored

### Upgrade notes
- No host or schema changes. Rebuild the Cloud Agent environment with Draft off so Build loads the pack.

## [0.2.1] - 2026-08-21

Public `/sitemap.xml`, generation logs, and the Admin Sitemaps section.

### Added
- `RecordingStudioSitemaps.rebuild!` as the one domain action for publish/unpublish hooks and Admin Rebuild
- Public `/sitemap.xml` of Publishable indexable URLs (`loc` + `lastmod` only)
- Generation logs for when a sitemap was written, how many URLs it held, and any error
- Admin Sitemaps section: four equal cards (Index size, Coverage, In the sitemap, Missing), last rebuild as the section subtitle, Open sitemap, Rebuild
- Build history Admin screen (`build_history`) from generation logs: Admin `date_range` on `built_at` defaulting to last 30 days, pages-over-time chart, and when / pages / result table. Result is `Ok` or `Failed` (or the real error). Chart x uses the same date language as the table; y stays on whole page counts. Dummy pins ApexCharts through `recording_studio_sitemaps/apexcharts.js` so ticks read `0`, `1`, `2` instead of `0.0`. The DateRangeInput trigger shows Admin’s `Last 30 days` preset label.
- Warning when the findable URL count heads toward 50,000
- Install generator mounts `/sitemap.xml` and asks the host for `public_base_url`
- Dummy seed with one findable page, one published page left out of the sitemap, and a short rebuild history so Index size is not a single point

### Changed
- Gemspec now depends on Admin `~> 2.0`, Publishable `= 0.2.0`, and FlatPack `~> 0.1.129`
- Dummy GitHub tags: Admin `2.0.1` and Publishable `v0.2.0`
- Dummy Page enables Publishable with `RecordingStudio::Capabilities::Publishable.to`
- Configuration is `public_base_url` and `url_count_warning_threshold` (template `api_key` / `enable_feature_x` / `timeout` are gone)
- Dummy default-layout head loads Flatpack CSS only. Sign out and Root Switchable stay out of the PageNav right slot
- Dummy Admin section uses Accessible avatars (`recording_studio_accessible_avatars`, `button_style: :primary`) and a Flatpack four-column widget row
- Dummy Accessible config sets `avatar_resolver` so staff on the admin root resolve to a Flatpack avatar group

### Removed
- Engine sample `recording_studio_sitemaps_pages` table. Sitemap rows are derived; only generation logs are stored.

### Upgrade notes
- Add Admin `2.0.1` and Publishable `v0.2.0` next to Recording Studio `v4.2.0`
- Set `config.public_base_url` to the public host search engines should see
- Run `bin/rails generate recording_studio_sitemaps:install` and `bin/rails generate recording_studio_sitemaps:migrations`
- Enable Publishable on types that should appear
- Enable `section :sitemaps` on the admin root and grant Accessible access. Do not use `user.admin?`
- If a host copied Sign out or a root switcher into `_default_layout_head.html.erb`, remove them. That partial should load Flatpack CSS only
- Set Accessible `avatar_resolver` if staff have names or photos. Admin already renders `recording_studio_accessible_avatars` in the section slot
- Admin’s default section grid is three columns. Four equal Sitemaps cards share one row when the host uses Flatpack Grid `cols: 4` (the dummy host does this)
- Pin `apexcharts` to `recording_studio_sitemaps/apexcharts.js` if Build history y labels still show `0.0`
- Drop any `recording_studio_sitemaps_pages` table if a host copied the old engine migration

## [0.1.0] - 2026-08-21

First product release of Recording Studio Sitemaps. A public `/sitemap.xml` of Publishable indexable URLs, with generation logs and Admin last-build / excluded URL views, is the product direction. This slice ships the gem identity and Recording Studio 4.2 host pins only. It does not emit XML, logs, Admin, a generator, or Publishable wiring.

### Added
- Gemspec dependencies `recording_studio`, `~> 4.2` and `recording_studio_accessible`, `~> 0.6`

### Changed
- Renamed the engine from the addon template to `recording_studio_sitemaps`
- Dummy GitHub tags: Recording Studio `v4.2.0`, Accessible `v0.6.1`, Root Switchable `v0.5.0`, FlatPack `v0.1.133`
- Dummy authenticated pages use Recording Studio's default layout chrome and load Flatpack CSS/JS (including `flat_pack/application` and Turbo). Devise sign-in keeps its own layout and still loads those assets. Root Switchable sits in the default-layout chrome.

### Removed
- Leftover template identity in the public README and gemspec
- Dummy starter docs pages
- Template example capability mixin
- Engine sample home controller

### Upgrade notes
- Point host and dummy Gemfiles at Recording Studio `v4.2.0` and Accessible `v0.6.1`
- Declare `spec.add_dependency "recording_studio", "~> 4.2"` and `spec.add_dependency "recording_studio_accessible", "~> 0.6"`
- Include `RecordingStudio::UsesDefaultLayout` (or set `layout "recording_studio/default_layout"`) for authenticated screens
- Do not expect `/sitemap.xml`, Admin, generation logs, or Publishable wiring from this version

[Unreleased]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.16.0...HEAD
[0.16.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.15.1...v0.16.0
[0.15.1]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.15.0...v0.15.1
[0.15.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.14.0...v0.15.0
[0.14.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.13.2...v0.14.0
[0.13.2]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.13.1...v0.13.2
[0.13.1]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.13.0...v0.13.1
[0.13.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.12.0...v0.13.0
[0.12.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.11.1...v0.12.0
[0.11.1]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.11.0...v0.11.1
[0.11.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.10.0...v0.11.0
[0.10.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.9.0...v0.10.0
[0.9.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.8.0...v0.9.0
[0.8.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.7.0...v0.8.0
[0.7.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.6.0...v0.7.0
[0.6.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.5.3...v0.6.0
[0.5.3]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.5.2...v0.5.3
[0.5.2]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.5.1...v0.5.2
[0.5.1]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.5.0...v0.5.1
[0.5.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/compare/v0.2.3...v0.3.0
[0.2.3]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/releases/tag/v0.2.3
[0.2.2]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/releases/tag/v0.2.2
[0.2.1]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/releases/tag/v0.2.1
[0.1.0]: https://github.com/bowerbird-app/RecordingStudio_sitemaps/releases/tag/v0.1.0
