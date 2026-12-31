# Upgrade notes

## Unreleased

## 0.16.0

Install Sitemaps `0.16.0`. No Sitemaps migration. Gemspec runtime floors stay the same.

### Host app

1. Development and dummy pins move to the current Recording Studio kit tags listed in `UPGRADING.md`.
2. Hosts that load Admin `2.34` or newer pin Orderable `v0.13.0`, add `AdminHomeWidget`, and run the Orderable and Trashable migrations.
3. Hosts on API `1.26` or newer set `config.root_type` and drop `api_management_authorization_required`.

### Verify

- Dummy `/admin/sections/sitemaps` still lists Coverage, In the sitemap, Missing, Index size, and Last build.
- Dummy public API config has `root_type` `Workspace`. Operations API config has `root_type` `AdminRoot`.

## 0.15.1

Install Sitemaps `0.15.1`. No Sitemaps migration. No new gem.

### Host app

1. Operations exclusions and build history declare `input_contract` fields. No host code change.
2. Rebuild and coverage stay without an input contract.

### Verify

- `RecordingStudioApi.registered_endpoint("sitemaps.exclusions", api: :operations).input_contract` lists `limit` and `offset`.
- `RecordingStudioApi.registered_endpoint("sitemaps.build_history", api: :operations).input_contract` lists `from`, `to`, `limit`, and `offset`.
- Call both GETs with an operations token that can view Admin.

## 0.15.0

Install Sitemaps `0.15.0`. No Sitemaps migration. No new gem.

### Host app

1. Operations API now also serves exclusions, build history, and coverage on `:operations` only.
2. Optional MCP: load Recording Studio MCP and the engine registers the named sitemap tools.

### Verify

- Call the three GET routes with an operations token that can view Admin.
- Confirm a public token cannot call them.

## 0.14.0

Install Sitemaps `0.14.0`. No Sitemaps migration. No new gem.

### Host app

1. Publish/unpublish patches one loc on the last successful sitemap. No host code change.
2. `RecordingStudioSitemaps.rebuild!` is still the Admin / operations full rebuild.

### Verify

- Publish a page and confirm `/sitemap.xml` gains that loc without a full rebuild.
- Unpublish it and confirm the loc is gone.

## 0.13.2

Install Sitemaps `0.13.2`. No Sitemaps migration. No new gem.

### Host app

1. `Admin.last_build_value` is an Integer (minutes, hours, or days, floored) or `-`. The unit is `Admin.last_build_metadata[:unit_label]`.
2. The Sitemaps section subtitle is `3 hours ago, at 21 Aug 2026, 15:30`, or `Last build failed 3 hours ago, at 21 Aug 2026, 15:30`.
3. English hosts need no locale change.

### Verify

```bash
bundle exec ruby -Itest test/admin_test.rb
```

## 0.13.1

Install Sitemaps `0.13.1`. No Sitemaps migration. Gemspec runtime floors are unchanged.

### Host app

1. No Sitemaps migration and no Recording Studio kit pin change.
2. This release only updates development and dummy lockfiles: puma `8.1.4`, websocket-driver `0.9.1` (websocket-extensions `0.3.0`), dummy net-ssh `7.3.10`, and dummy Brakeman `8.1.1`. Root and dummy `.ruby-version` are `3.3.14`.
3. A host that still resolves puma `8.1.1`, net-ssh `7.3.8`, or websocket-driver `0.8.2` should update those gems in its own lockfile. A host still on Ruby `3.3.13` or older should move to `3.3.14` or another patched release (`3.4.13`, `4.0.10`).

## 0.13.0

Install Sitemaps `0.13.0`. No Sitemaps migration. Gemspec runtime floors are unchanged.

### Host app

1. Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not.
2. flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual `flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration.
3. Hosts that load Recording Studio API 1.12 or newer need `config/recording_studio_api.yml`. Copy API migration `20261117000024_add_owner_to_recording_studio_api_api_clients` before provisioning clients that store an owner.
4. Development and dummy pins: Recording Studio `~> 7.8` (`v7.8.0`), Flatpack `~> 0.2` (`v0.2.0`), Accessible `~> 0.58` (`v0.58.0`), Admin `~> 2.20` (`v2.20.0`), API `~> 1.21` (`v1.21.2`), Icons `~> 0.5` (`v0.5.0`), Logs `~> 0.9` (`v0.9.0`), Metrics `~> 0.10` (`v0.10.0`), Moveable `~> 6.1` (`v6.1.0`), Publishable `~> 1.5` (`v1.5.0`), Trashable `~> 1.3` (`v1.3.0`). Dummy also pins Cache `~> 0.8` (`v0.8.0`) and Root Switchable `~> 0.17` (`v0.17.0`).

### Verify

```bash
bundle exec gem build recording_studio_sitemaps.gemspec
```

## 0.12.0

Install Sitemaps `0.12.0`. No Sitemaps migration. Recording Studio is `>= 7.0`, `< 8.0`. Accessible is `>= 0.44.0`, `< 2.0`. Admin is `>= 2.16.0`, `< 3.0`. Metrics is `>= 0.9.0`, `< 2.0`. Publishable is `>= 0.18.1`, `< 2.0`.

### Host app

1. Leave dummy and development Gemfile pins where they are.
2. Hosts may resolve Accessible, Metrics, and Publishable 1.x, and Admin 2.x at or above `2.16.0`.
3. English hosts need no locale change.

### Verify

```bash
bundle exec gem build recording_studio_sitemaps.gemspec
```

## 0.11.1

Install Sitemaps `0.11.1`. No Sitemaps migration. Publishable is `>= 0.18.1`, `< 1.0`. That release needs API `>= 0.24`, `< 1.0` and Flatpack `>= 0.1.341`. API `0.24` needs Moveable `>= 5.0`, `< 6.0`.

### Host app

1. Pin Publishable `v0.18.1`, API `v0.24.0`, and Moveable `v5.0.0`.
2. Remove a local `recording_studio_trashable_kept_sql` stand-in. API `0.24` does not call it.
3. Leave Flatpack on `v0.1.357` or any tag at or above `v0.1.341`. English hosts need no locale change.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.11.0

Install Sitemaps `0.11.0`. No Sitemaps migration. Recording Studio is `>= 7.0`, `< 8.0`. Accessible is `>= 0.44.0`, `< 1.0`. Admin is `>= 2.16.0`. Metrics is `>= 0.9.0`, `< 1.0`. Publishable is `>= 0.18.0`, `< 1.0`.

### Host app

1. Pin Recording Studio `v7.0.0`. Create roots with `RecordingStudio.create_root_recording!(recordable, actor:)`. Leave `root_recording_for` for lookups.
2. Replace `config.allow_unauthorized_writes` with `config.authorize_write`. Writes still need an actor. Admin `2.16` has no `site_admin_recording_resolver`. Set Accessible `admin_root_resolver` and point Admin `access_recording_resolver` at `RecordingStudioAccessible.admin_root(context:)`.
3. Copy core's event `root_recording_id` migration when that column is missing. Copy Publishable `0.18.0`'s drop of `index_rs_publishable_child_per_parent`, run `bin/rails generate recording_studio:single_child_index`, then migrate.
4. English hosts need no locale change.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.10.0

Install Sitemaps `0.10.0`. No migration. Hosts that only publish indexable pages keep `/sitemap.xml` with no setup. The Publishable walk is the default source `:publishable`. Unregister it to replace it.

Other gems register their own rules from an initializer: a filter that returns `false` or a reason when the public should not see an entry, and a source that yields URLs this gem does not know. A filter exception drops that entry. A source exception fails the rebuild and leaves the last good sitemap in place. `UrlSet` is gone. Coverage counts offered entries. Exclusions names the filter and the reason.

## 0.9.0

Install Sitemaps `0.9.0`. No migration. Optional operations rebuild at `POST /recording_studio_api/apis/operations/v1/sitemaps/rebuild`. No gemspec dependency on `recording_studio_api`. Last-build metrics are unchanged.

### Host app

1. Load Recording Studio API and configure an `:operations` named API if you want the JSON rebuild.
2. Grant Accessible `:view` on AdminRoot to the API client actor. Same check as Admin Rebuild HTML (`Api::Access.can_view?`).
3. English hosts need no locale change. Sitemaps adds no new engine migration.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.8.0

Install Sitemaps `0.8.0`. No migration. Rebuild is POST-only with CSRF. Public `/sitemap.xml` no longer rebuilds on miss. Failed Admin rows say `Failed`. Dummy kit pins FlatPack `v0.1.341`, Accessible `v0.24.1`, Metrics `v0.7.2`, Logs `v0.7.3`, Trashable `v0.12.2`, Cache `v0.6.2`, Root Switchable `v0.11.5`. Admin stays `v2.8.0`. Rails `8.1.4.1` in both lockfiles. Gemspec floors stay as 0.7.0.

### Host app

1. Change any GET Rebuild bookmark or link to `POST /recording_studio_sitemaps/rebuild` with a CSRF token. Dummy Admin registers Rebuild as a POST PageNav action because Admin 2.8 `link` has no `method:`.
2. Do not expect `/sitemap.xml` to write a generation log. Rebuild from Admin or a publish hook first.
3. English hosts need no locale change. Sitemaps adds no new engine migration.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.6.1

Install Sitemaps `0.6.1`. No migration. Index size and Build history y labels come from Admin 2.8 / FlatPack `integer_ticks`. Do not pin `apexcharts` to `recording_studio_sitemaps/apexcharts.js`. That file is still shipped and deprecated.

### Host app

1. Remove `pin "apexcharts", to: "recording_studio_sitemaps/apexcharts.js"` from the host importmap if you added it for whole-number ticks. Use FlatPack’s ApexCharts pin.
2. Do not copy Admin’s `_widget.html.erb` into the host. Admin 2.8 already passes `integer_ticks:` on mini charts.
3. English hosts need no locale change. Sitemaps adds no new engine migration.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.6.0

Raise Recording Studio to GitHub tag `v6.3.0` (`>= 6.3.0`). Raise Admin to `v2.8.0` (`>= 2.8.0`). Raise Accessible to `v0.23.1` (`>= 0.23.1`). Raise Metrics to `v0.7.0` (`>= 0.7.0, < 1.0`). Raise Trashable to `v0.12.0`. Pin Logs `v0.7.1` (Admin 2.8 runtime). Raise Publishable to `v0.13.0` (`>= 0.13.0`). Raise dummy Root Switchable to `v0.11.0`. Dummy and root FlatPack stay `v0.1.331`.

- Recording Studio `>= 6.3.0` (GitHub tag `v6.3.0`) — core 6 layout (`recording_studio_layout`, `flat_pack_page_nav`); Admin 2.8.0 requires this floor
- Accessible `>= 0.23.1` (GitHub tag `v0.23.1`) — Admin 2.8.0 development kit pin; no Sitemaps-owned Accessible migration
- Publishable `>= 0.13.0` (GitHub tag `v0.13.0`) — 0.8.0 still requires core `~> 4.2`, so Bundler cannot keep that tag beside core 6.3.0
- Trashable GitHub tag `v0.12.0` — Admin 2.8.0 kit pin; query-only in this host (`require: false`)
- Admin `>= 2.8.0` (GitHub tag `v2.8.0`) — DateRangeInput hash preset `{ key: :last_30_days, label: "Last 30 days", days: 31 }`; also pin Logs `v0.7.1`, Metrics `v0.7.0`, and Trashable `v0.12.0`
- Dummy Root Switchable tag `v0.11.0` — 0.10.0 still requires core `~> 4.1`
- Dummy and root FlatPack GitHub tag `v0.1.331` (`>= 0.1.331`)

### Host app

1. Pin Recording Studio at GitHub tag `v6.3.0` (`>= 6.3.0`). Follow core’s 6.x upgrade notes for layout (`recording_studio_layout`, `content_for :title`, `flat_pack_page_nav`). English hosts need no locale change.
2. Pin Accessible at GitHub tag `v0.23.1` (`>= 0.23.1`). From `0.13.x`, run `bin/rails generate recording_studio_accessible:migrations` and `bin/rails db:migrate` so `0.14.0` action-audience tables land (`recording_studio_access_constraints`, `recording_studio_access_rules`). Also pin Metrics `v0.7.0` and Trashable `v0.12.0` with `require: false` so Bundler can resolve Accessible’s query-only Trashable dependency. English hosts need no locale change.
3. Pin Publishable at GitHub tag `v0.13.0` (`>= 0.13.0`). English hosts need no locale change. Optional: subscribe to `RecordingStudioPublishable.subscribe` for published/unpublished/revised notifications added in `0.7.0`. Hosts missing `social_image_attachment_recording_id` on `recording_studio_publishable_publishables` should run `bin/rails generate recording_studio_publishable:migrations` then `bin/rails db:migrate` (revising a publishable requires that column).
4. Pin Admin at GitHub tag `v2.8.0` and FlatPack at `v0.1.331` (`recording_studio_admin >= 2.8.0`, `flat_pack >= 0.1.331`). Also pin Logs `v0.7.1`, Metrics `v0.7.0`, and Trashable `v0.12.0` with `require: false` next to Admin. Build history uses Admin’s hash date-range preset. Do not copy `_filter_fields` or prepend DateRangeInput. English hosts need no locale change. Dummy default layout comes from core 6. Dummy Admin cards use Admin’s `_widget.html.erb` (`border: :strong`). Do not copy that partial into the host.
5. If the host uses Root Switchable, pin it at GitHub tag `v0.11.0` (dummy-tested) and Metrics at `v0.7.0`. Root Switchable `0.10.0` cannot install beside core 6.3.0. English hosts that leave `page_copy` unset or use plain Strings need no locale change. Do not set required `page_copy` keys to `nil`.
6. Run `bin/rails generate recording_studio_accessible:migrations` and `bin/rails db:migrate` if you are on Accessible `0.9.x` or older. That adds `depends_on_recording_id`, the access invitations table, and string roles on `recording_studio_accesses`.
7. Grant access through Accessible services (`bootstrap_owner_access!`, `grant_access`). `RecordingStudio::Access` is readonly. Roles are strings (`view`, `edit`, `admin`).
8. To translate Accessible UI/mail, copy `recording_studio.accessible.*` into host locale files. English hosts need no locale change.
9. Sitemaps adds no new engine migration.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.5.1

Install Sitemaps `0.5.1`. No migration. `recording_studio_metrics` is `>= 0.3, < 0.6`. Example GitHub tag is `v0.5.0`. Hosts on Metrics `0.3.x` stay valid.

## 0.5.0

Install Sitemaps `0.5.0`. No migration. The Sitemaps Admin section shows Last build as time ago from `sitemaps.last_build_age`. No new gem.

## 0.4.0

Install Sitemaps `0.4.0`. No migration. Add `recording_studio_metrics` at tag `v0.3.1` (`~> 0.3`) and call `RecordingStudioMetrics::Api.register!(api: :operations)` once to expose the `sitemaps.*` build metrics.

## 0.3.0

Install Sitemaps `0.3.0`. No migration. English hosts need no locale change.

Rebuild flashes use `recording_studio.sitemaps.flashes.*`. Admin DSL values stay main’s English literals (not callables). Public helpers `Admin.last_build_line`, `coverage_info`, `findable_items`, `missing_items`, and `index_size_series` still return main's English literals. Exclusion reasons stay English. See `UPGRADING.md`.

Copy new `recording_studio.sitemaps.flashes.*` keys into host locale files when translating.

## 0.2.3

Raise Accessible to `~> 0.9` and relax Publishable to `~> 0.2.0`.

- Accessible `~> 0.9` (dummy GitHub tag `v0.9.1`)
- Publishable `~> 0.2.0` (dummy GitHub tag `v0.2.1`)

### Host app

1. Pin Accessible at `~> 0.9` and resolve it from GitHub tag `v0.9.1`.
2. Pin Publishable at `~> 0.2.0` and resolve it from GitHub tag `v0.2.1`. Remove any `= 0.2.0` pin.
3. If you are on Accessible `0.7.x` or older, run `bin/rails generate recording_studio_accessible:migrations`. Then run `bin/rails db:migrate`. That adds `depends_on_recording_id` on `recording_studio_accesses`. Sitemaps adds no new engine migration.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.2.1

This slice ships the public sitemap, generation logs, and Admin.

- Recording Studio `~> 4.2` (dummy GitHub tag `v4.2.0`)
- Accessible `~> 0.6` (dummy GitHub tag `v0.6.1`)
- Admin `~> 2.0` (dummy GitHub tag `2.0.1`)
- Publishable `= 0.2.0` (dummy GitHub tag `v0.2.0`)
- FlatPack dummy tag `v0.1.133`

### Host app

1. Add Admin and Publishable next to this gem. Publishable must not depend on Sitemaps.
2. Run `bin/rails generate recording_studio_sitemaps:install` and `bin/rails generate recording_studio_sitemaps:migrations`.
3. Set `RecordingStudioSitemaps.configuration.public_base_url` to the public host.
4. Enable Publishable with `include RecordingStudio::Capabilities::Publishable.to(...)` on types that should appear.
5. Enable `section :sitemaps` on the admin root and grant Accessible access to that root. Admin requires the current root to be that admin root.
6. Drop `recording_studio_sitemaps_pages` if a host copied the old engine migration. Sitemap URLs are derived; only generation logs are stored.
7. Do not put Sign out or a root switcher in `_default_layout_head.html.erb`. That partial loads Flatpack CSS. Core owns back/close. Set Accessible `avatar_resolver` so the Admin slot can show who has access.
8. Last build reads `RecordingStudioMetrics` `sitemaps.last_build_age` (seconds since stored `GenerationLog.built_at`) and shows time ago in words. Index size and Build history read generation logs. Build history uses Admin `filter :date_range, field: :built_at, default: :last_30_days`. Admin’s DateRangeInput hash preset (`days: 31`) makes the trigger show `Last 30 days`. Result is Ok / Failed (or the error). Chart dates match the When column; page-count ticks stay whole numbers. Do not mark Sitemaps widgets `view_variant: :compact`.
9. Pin `apexcharts` to `recording_studio_sitemaps/apexcharts.js` if Build history y labels still show `0.0`. Flatpack Chart cannot pass a JS formatter through JSON; ApexCharts 3.45 still paints `.0` when `decimalsInFloat` is `0`. **Deprecated in 0.6.1:** remove that pin and use Admin / FlatPack `integer_ticks` instead. The wrapper file remains shipped for hosts that still pin it.
10. Admin’s section grid is three columns. The dummy host overrides that view to Flatpack `cols: 4`. Last build, Index size, Coverage, In the sitemap, and Missing share that row. The fifth card wraps.

`RecordingStudioSitemaps.rebuild!` walks every source. Admin Rebuild and the operations API rebuild still call it. Publish and unpublish patch one loc on the last successful closed urlset, or call `rebuild!` when there is no patchable log. Extra registered sources refresh only on `rebuild!`. `lastmod` on other locs refreshes only on `rebuild!`. A failed patch shows `Failed` in Admin; `/sitemap.xml` serves the last successful blob. Each publish appends a `GenerationLog` row. Pruning old rows is a possible follow-up; this gem does not prune.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.1.0

This repo is now Recording Studio Sitemaps, not the addon starting point.

- Ruby 3.3 or newer
- Rails 8.1 or newer
- Recording Studio `~> 4.2` (dummy GitHub tag `v4.2.0`)
- Accessible `~> 0.6` (dummy GitHub tag `v0.6.1`)
- Root Switchable dummy tag `v0.5.0` when the dummy host uses it
- FlatPack dummy tag `v0.1.133`

### Host app

1. Change the gem name from the old addon starting point to `recording_studio_sitemaps`.
2. Add `recording_studio`, `~> 4.2` and `recording_studio_accessible`, `~> 0.6`.
3. Run `bin/rails generate recording_studio_sitemaps:install` and `bin/rails generate recording_studio_sitemaps:migrations`.
4. Include `RecordingStudio::UsesDefaultLayout` on authenticated host screens.

This version does not emit `/sitemap.xml`, write generation logs, mount an Admin section, or wire Publishable.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```
