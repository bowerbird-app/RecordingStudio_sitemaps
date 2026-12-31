# frozen_string_literal: true

require "test_helper"

class RecordingStudioSitemapsTest < Minitest::Test
  def test_version_matches_release
    assert_equal "0.16.0", ::RecordingStudioSitemaps::VERSION
  end

  def test_engine_exists
    assert_kind_of Class, ::RecordingStudioSitemaps::Engine
  end

  def test_gemspec_pins_recording_studio_and_accessible
    gemspec = File.read(File.expand_path("../recording_studio_sitemaps.gemspec", __dir__))

    assert_includes gemspec, 'spec.add_dependency "recording_studio", ">= 7.0", "< 8.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_accessible", ">= 0.44.0", "< 2.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_admin", ">= 2.16.0", "< 3.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_publishable", ">= 0.18.1", "< 2.0"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio_publishable", ">= 0.18.0", "< 1.0"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio_publishable", ">= 0.18.1", "< 1.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_metrics", ">= 0.9.0", "< 2.0"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio_accessible", ">= 0.44.0", "< 1.0"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio_metrics", ">= 0.9.0", "< 1.0"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio_metrics", ">= 0.3", "< 1.0"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio_metrics", "~> 0.3"'
    assert_includes gemspec, 'spec.add_dependency "flat_pack", ">= 0.1.331"'
    refute_includes gemspec, 'spec.add_dependency "flat_pack", "~> 0.1.129"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio", "~> 4.2"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio", "~> 4.1"'
    refute_includes gemspec, "= 0.2.0"
    refute_includes gemspec, 'spec.add_dependency "recording_studio_publishable", "~> 0.4"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio_accessible", "~> 0.6"'
    refute_includes gemspec, "internal template"
    assert_includes gemspec, "https://github.com/bowerbird-app/RecordingStudio_sitemaps"
    refute_includes gemspec, "https://github.com/bowerbird-app/recording_studio_sitemaps"
    refute_includes gemspec, "RecordingStudio_gem_template"
    refute_includes gemspec, 'spec.add_dependency "recording_studio_api"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio_mcp"'
  end

  def test_dummy_gemfile_pins_core_7_github_tags
    gemfile = File.read(File.expand_path("dummy/Gemfile", __dir__))

    refute_includes gemfile, "widen_recording_studio_requirement"
    refute File.exist?(File.expand_path("support/widen_recording_studio_requirement.rb", __dir__))
    assert_github_pins gemfile, [
      ["recording_studio", "~> 7.8", "bowerbird-app/RecordingStudio", "v7.17.0"],
      ["recording_studio_accessible", "~> 0.71", "bowerbird-app/RecordingStudio_accessible", "v0.71.0"],
      ["recording_studio_admin", "~> 2.20", "bowerbird-app/RecordingStudio_admin", "v2.35.0"],
      ["recording_studio_publishable", "~> 1.5", "bowerbird-app/RecordingStudio_publishable", "v1.19.0"],
      ["recording_studio_root_switchable", "~> 0.23", "bowerbird-app/RecordingStudio_root_switchable", "v0.23.0"],
      ["recording_studio_metrics", "~> 0.12", "bowerbird-app/RecordingStudio_metrics", "v0.12.0"],
      ["recording_studio_trashable", "~> 1.3", "bowerbird-app/RecordingStudio_trashable", "v1.4.0", false],
      ["recording_studio_orderable", "~> 0.13", "bowerbird-app/RecordingStudio_orderable", "v0.13.0"],
      ["recording_studio_logs", "~> 0.10", "bowerbird-app/RecordingStudio_logs", "v0.10.0"],
      ["recording_studio_moveable", "~> 6.1", "bowerbird-app/RecordingStudio_moveable", "v6.2.0", false],
      ["recording_studio_cache", "~> 0.11", "bowerbird-app/RecordingStudio_cache", "v0.11.0"],
      ["recording_studio_api", "~> 1.21", "bowerbird-app/RecordingStudio_api", "v1.34.0"],
      ["flat_pack", "~> 0.5", "bowerbird-app/flatpack", "v0.5.42"]
    ]
    refute_includes gemfile, 'tag: "v4.7.0"'
    refute_includes gemfile, 'tag: "v2.4.0"'
    refute_includes gemfile, 'tag: "v0.1.329"'
    root_gemfile = File.read(File.expand_path("../Gemfile", __dir__))
    assert_github_pins root_gemfile, [
      ["recording_studio", "~> 7.8", "bowerbird-app/RecordingStudio", "v7.17.0"],
      ["recording_studio_admin", "~> 2.20", "bowerbird-app/RecordingStudio_admin", "v2.35.0"],
      ["flat_pack", "~> 0.5", "bowerbird-app/flatpack", "v0.5.42"],
      ["recording_studio_accessible", "~> 0.71", "bowerbird-app/RecordingStudio_accessible", "v0.71.0"],
      ["recording_studio_metrics", "~> 0.12", "bowerbird-app/RecordingStudio_metrics", "v0.12.0"],
      ["recording_studio_logs", "~> 0.10", "bowerbird-app/RecordingStudio_logs", "v0.10.0"],
      ["recording_studio_trashable", "~> 1.3", "bowerbird-app/RecordingStudio_trashable", "v1.4.0", false],
      ["recording_studio_publishable", "~> 1.5", "bowerbird-app/RecordingStudio_publishable", "v1.19.0"],
      ["recording_studio_orderable", "~> 0.13", "bowerbird-app/RecordingStudio_orderable", "v0.13.0"],
      ["recording_studio_cache", "~> 0.11", "bowerbird-app/RecordingStudio_cache", "v0.11.0"],
      ["recording_studio_moveable", "~> 6.1", "bowerbird-app/RecordingStudio_moveable", "v6.2.0", false],
      ["recording_studio_api", "~> 1.21", "bowerbird-app/RecordingStudio_api", "v1.34.0", false]
    ]
    refute_includes root_gemfile, 'tag: "v2.9.0"'
    refute_includes root_gemfile, 'tag: "v4.7.0"'
    refute_includes root_gemfile, 'tag: "v0.1.329"'
    refute_includes gemfile, "recording_studio/v3.0.0"
    refute_includes gemfile, 'tag: "v0.5.3"'
    refute_includes gemfile, 'tag: "v0.1.198"'
    refute_includes gemfile, 'tag: "0.3.1"'
  end

  def test_dummy_schema_uses_accessible_0_11_string_roles
    schema = File.read(File.expand_path("dummy/db/schema.rb", __dir__))

    assert_includes schema, 'create_table "recording_studio_access_invitations"'
    assert_includes schema, 't.string "role", default: "view", null: false'
    refute_includes schema, 't.integer "role"'
    assert_includes schema, 'create_table "recording_studio_access_constraints"'
    assert_includes schema, 'create_table "recording_studio_access_rules"'
    assert_includes schema, 't.uuid "social_image_attachment_recording_id"'
  end

  def test_does_not_ship_copied_core_hooks_or_template_leftovers
    refute File.exist?(File.expand_path("../lib/recording_studio_sitemaps/hooks.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_sitemaps/services/base_service.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_sitemaps/services/example_service.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_sitemaps/capabilities/example.rb", __dir__))
    refute File.exist?(File.expand_path("../app/controllers/recording_studio_sitemaps/home_controller.rb", __dir__))
    refute File.exist?(File.expand_path("../docs/gem_template", __dir__))
  end

  def test_dummy_app_uses_recording_studio_default_layout
    application_controller_path = File.expand_path("dummy/app/controllers/application_controller.rb", __dir__)
    controller_source = File.read(application_controller_path)

    assert_includes controller_source, "recording_studio_layout"
    assert_includes controller_source, 'devise_controller? ? "application" : nil'
    refute_includes controller_source, "def application_layout"
    refute_includes controller_source, "UsesDefaultLayout"
    engine_controller = File.read(
      File.expand_path("../app/controllers/recording_studio_sitemaps/application_controller.rb", __dir__)
    )
    refute_includes engine_controller, 'layout "application"'
    refute_includes controller_source, "flat_pack_sidebar"
    refute File.exist?(File.expand_path("dummy/app/views/layouts/recording_studio/default_layout.html.erb", __dir__))
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack_sidebar.html.erb", __dir__))
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack/_sidebar.html.erb", __dir__))
  end

  def test_dummy_login_layout_keeps_flatpack_assets_without_tight_main_offset
    application_layout = File.read(File.expand_path("dummy/app/views/layouts/application.html.erb", __dir__))

    assert_includes application_layout, '<html data-theme="rounded">'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/variables"'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/application"'
    assert_includes application_layout, "javascript_importmap_tags"
    assert_includes application_layout, "FlatPack::Alert::Component"
    assert_includes application_layout, "min-h-screen"
    refute_includes application_layout, "mt-28"
    refute_includes application_layout, "flat_pack_sidebar"
  end

  def test_dummy_pins_turbo_and_loads_flatpack_js
    application_js = File.read(File.expand_path("dummy/app/javascript/application.js", __dir__))
    importmap = File.read(File.expand_path("dummy/config/importmap.rb", __dir__))

    assert_includes application_js, 'import "@hotwired/turbo-rails"'
    refute_includes application_js, 'import { application } from "controllers/application"'
    assert_includes importmap, 'pin "@hotwired/turbo-rails", to: "turbo.min.js"'
    refute_includes importmap, 'pin "flat_pack/heroicons"'
    refute_includes importmap, "icon_controller"
    install_page = File.read(File.expand_path("dummy/install_page.html", __dir__))
    refute_includes install_page, "flat_pack/heroicons"
    refute_includes install_page, "icon_controller"
    refute_includes importmap, 'pin "apexcharts", to: "recording_studio_sitemaps/apexcharts.js"'
    refute_includes importmap, "recording_studio_sitemaps/apexcharts.js"

    wrapper = File.read(File.expand_path("../app/javascript/recording_studio_sitemaps/apexcharts.js", __dir__))
    assert_includes wrapper, "Deprecated since 0.6.1"
    assert_includes wrapper, "integer_ticks"
    assert_includes wrapper, "decimalsInFloat"
    assert_includes wrapper, "Math.round"

    admin_widget = File.read(
      RecordingStudioAdmin::Engine.root.join("app/views/recording_studio_admin/shared/_widget.html.erb")
    )
    admin_chart = File.read(
      RecordingStudioAdmin::Engine.root.join("app/views/recording_studio_admin/screens/_chart.html.erb")
    )
    assert_includes admin_widget, "integer_ticks: presenter.mini_chart_integer_ticks?"
    assert_includes admin_chart, "integer_ticks: RecordingStudioAdmin::Widgets::Presenter.integer_ticks?"
  end

  def test_dummy_default_layout_head_loads_flatpack_css_only
    default_layout_head = File.read(
      File.expand_path("dummy/app/views/recording_studio/_default_layout_head.html.erb", __dir__)
    )

    assert_includes default_layout_head, 'stylesheet_link_tag "flat_pack/application"'
    refute_includes default_layout_head, "recording_studio_root_switch_dropdown"
    refute_includes default_layout_head, "recording_studio_page_nav_right"
    refute_includes default_layout_head, "Sign out"
    refute_includes default_layout_head, "Sign in"
    refute_includes default_layout_head, "destroy_user_session_path"
    refute_includes default_layout_head, "dummy_page_nav"
  end

  def test_dummy_admin_section_uses_equal_widget_row_and_accessible_avatars
    section_view = File.read(
      File.expand_path("dummy/app/views/recording_studio_admin/sections/show.html.erb", __dir__)
    )
    accessible = File.read(
      File.expand_path("dummy/config/initializers/recording_studio_accessible.rb", __dir__)
    )
    section_definition = File.read(
      File.expand_path("../lib/recording_studio_sitemaps/admin/section.rb", __dir__)
    )

    assert_includes section_view, "recording_studio_admin_page_heading"
    assert_includes section_view, "recording_studio_accessible_avatars"
    assert_includes section_view, "button_style: :primary"
    assert_includes section_view, "cols: 4"
    refute_includes section_view, "recording_studio_page_nav("
    refute File.exist?(
      File.expand_path("dummy/app/views/recording_studio_admin/shared/_widget.html.erb", __dir__)
    )
    admin_widget = File.read(
      RecordingStudioAdmin::Engine.root.join("app/views/recording_studio_admin/shared/_widget.html.erb")
    )
    assert_includes admin_widget, "border: :strong"
    refute_includes admin_widget, "style: :outlined"
    assert_includes admin_widget, "integer_ticks: presenter.mini_chart_integer_ticks?"
    refute_includes section_view, "Sign out"
    refute_includes section_view, "recording_studio_root_switch"
    refute_includes section_view, "+ Access"
    assert_includes accessible, "avatar_resolver"
    refute_includes section_definition, "view_variant: :compact"
    refute_includes section_definition, "link :last_build"
    assert_includes section_view, "method: :post"
    assert_includes section_view, "FlatPack::Button::Component.new"
    assert_includes section_view, "link.name == :rebuild"
  end

  def test_dummy_tailwind_keeps_flatpack_theme_selection_in_flatpack
    tailwind_source = File.read(File.expand_path("dummy/app/assets/tailwind/application.css", __dir__))

    assert_includes tailwind_source, "../../../vendor/bundle/**/flatpack/app/components/**/*.{rb,erb}"
    assert_includes tailwind_source, "flatpack-*/app/components/**/*.{rb,erb}"
    assert_includes tailwind_source, "../../../vendor/bundle/**/recording_studio/app/views/**/*.erb"
    assert_includes tailwind_source, "recordingstudio-*/app/views/**/*.erb"
    assert_includes tailwind_source, "mise/installs/ruby/**/bundler/gems/flatpack-*/app/components"
    refute_includes tailwind_source, "@theme"
    refute_includes tailwind_source, ":root {"
    refute_includes tailwind_source, "--color-fp-primary"
  end

  def test_recording_studio_keeps_strict_recordable_declarations_enabled
    initializer_path = File.expand_path("dummy/config/initializers/recording_studio.rb", __dir__)
    initializer_source = File.read(initializer_path)

    assert_includes initializer_source, "config.authorize_write = ->(**) { true }"
    refute_includes initializer_source, "allow_unauthorized_writes"
    accessible_initializer = File.read(
      File.expand_path("dummy/config/initializers/recording_studio_accessible.rb", __dir__)
    )
    admin_initializer = File.read(
      File.expand_path("dummy/config/initializers/recording_studio_admin.rb", __dir__)
    )
    assert_includes accessible_initializer, "config.admin_root_resolver"
    assert_includes admin_initializer, "RecordingStudioAccessible.admin_root(context: context)"
    refute_includes admin_initializer, "site_admin_recording_resolver"
    refute File.exist?(
      File.expand_path("dummy/config/initializers/recording_kept_sql_bridge.rb", __dir__)
    )
    refute_includes initializer_source, "recording_studio_trashable_kept_sql"
    assert_includes initializer_source, "config.require_recordable_declarations = true"
    assert_includes initializer_source, '"AdminRoot"'
    assert_includes initializer_source, '"RecordingStudioPublishable::Publishable"'
    assert_includes initializer_source, 'config.app_name = "Dummy host"'
    refute_includes initializer_source, "Addon Template"
    refute_includes initializer_source, "config.include_children"
    refute_includes initializer_source, "config.features."
    refute_includes initializer_source, "v3"
  end

  def test_dummy_readme_explains_dummy_app_purpose
    readme_path = File.expand_path("dummy/README.md", __dir__)
    readme_source = File.read(readme_path)

    assert_includes readme_source, "This Rails app exists to prove Recording Studio Sitemaps"
    assert_includes readme_source, "/recording_studio"
    assert_includes readme_source, "redirects to `/`"
    refute_includes readme_source, "flat_pack_sidebar"
    refute_includes readme_source, "/docs/"
  end

  def test_product_readme_is_the_sitemaps_guide
    readme = File.read(File.expand_path("../README.md", __dir__))

    assert_includes readme, "Recording Studio Sitemaps"
    assert_github_pins readme, [
      ["recording_studio", "~> 7.8", "bowerbird-app/RecordingStudio", "v7.17.0"],
      ["recording_studio_accessible", "~> 0.71", "bowerbird-app/RecordingStudio_accessible", "v0.71.0"],
      ["flat_pack", "~> 0.5", "bowerbird-app/flatpack", "v0.5.42"],
      ["recording_studio_publishable", "~> 1.5", "bowerbird-app/RecordingStudio_publishable", "v1.19.0"],
      ["recording_studio_api", "~> 1.21", "bowerbird-app/RecordingStudio_api", "v1.34.0", false],
      ["recording_studio_moveable", "~> 6.1", "bowerbird-app/RecordingStudio_moveable", "v6.2.0", false],
      ["recording_studio_logs", "~> 0.10", "bowerbird-app/RecordingStudio_logs", "v0.10.0"],
      ["recording_studio_metrics", "~> 0.12", "bowerbird-app/RecordingStudio_metrics", "v0.12.0"],
      ["recording_studio_admin", "~> 2.20", "bowerbird-app/RecordingStudio_admin", "v2.35.0"]
    ]
    refute_includes readme, "v0.1.329"
    assert_includes readme, "/sitemap.xml"
    refute_includes readme, "v0.18.0"
    refute_includes readme, "API stays `v0.23.0`"
    refute_includes readme, "v4.1.1"
    refute_includes readme, "v4.7.0"
    refute_includes readme, "v2.4.0"
    refute_includes readme, "v2.5.1"
    refute_includes readme, "v3 declarations"
    refute_includes readme, "RecordingStudio v3"
    refute_includes readme, "ExampleService"
    refute_includes readme, "internal template"
    refute_includes readme, "admin@admin.com"
    refute_includes readme, "recording_studio/v3.0.0"
  end

  def test_dummy_home_page_is_a_workspace_slice_not_a_landing
    view_path = File.expand_path("dummy/app/views/home/index.html.erb", __dir__)
    view_source = File.read(view_path)
    controller_source = File.read(File.expand_path("dummy/app/controllers/home_controller.rb", __dir__))

    refute File.exist?(
      File.expand_path("dummy/config/initializers/recording_studio_page_nav_kwargs.rb", __dir__)
    )
    assert_includes controller_source, "current_root_recordable"
    assert_includes view_source, "content_for :title"
    assert_includes view_source, "flat_pack_page_nav"
    assert_includes view_source, "back_href: root_path"
    assert_includes view_source, "anchor_href: root_path"
    refute_includes view_source, "recording_studio_page_nav"
    refute_includes view_source, "FlatPack::PageTitle::Component"
    refute_includes view_source, "Dummy host"
    refute_includes view_source, "proves the"
    refute_includes view_source, "admin@admin.com"
    refute_includes view_source, "Sitemap XML"
    refute_includes view_source, "FlatPack::Card::Component"
    refute_includes view_source, "dummy_page_nav"
    refute_includes view_source, "Sign out"
    refute_includes view_source, "recording_studio_root_switch_dropdown"
    refute_includes view_source, "Template Demo"
    refute_includes view_source, "FlatPack::Breadcrumb::Component"
  end

  def test_dummy_does_not_ship_starter_docs
    refute File.exist?(File.expand_path("dummy/app/controllers/docs_controller.rb", __dir__))
    assert_empty Dir[File.expand_path("dummy/app/views/docs/**/*.erb", __dir__)]
  end

  def test_engine_does_not_ship_a_home_view
    view_path = File.expand_path("../app/views/recording_studio_sitemaps/home/index.html.erb", __dir__)

    refute File.exist?(view_path)
  end

  def test_slice_ships_sitemap_xml_and_admin
    assert File.exist?(File.expand_path("../app/controllers/recording_studio_sitemaps/sitemaps_controller.rb", __dir__))
    assert File.exist?(File.expand_path("../lib/recording_studio_sitemaps/admin.rb", __dir__))
    engine_routes = File.read(File.expand_path("../config/routes.rb", __dir__))
    assert_includes engine_routes, 'post "rebuild"'
    refute_includes engine_routes, 'get "rebuild"'
  end

  def test_dummy_page_enables_publishable
    page_source = File.read(File.expand_path("dummy/app/models/page.rb", __dir__))

    assert_includes page_source, "RecordingStudio::Capabilities::Publishable.to"
  end

  def test_dummy_admin_grants_use_an_existing_manager
    helper = File.read(File.expand_path("dummy/test/support/admin_access_helpers.rb", __dir__))
    seeds = File.read(File.expand_path("dummy/db/seeds.rb", __dir__))

    assert_includes helper, "bootstrap_owner_access!"
    assert_includes helper, "existing_test_access_manager"
    refute_includes helper, "manager_actor: actor"
    assert_includes seeds, "bootstrap_owner_access!"
    refute_includes seeds, "manager_actor: actor"
  end

  def test_dummy_html_uses_rounded_theme
    application_layout = File.read(File.expand_path("dummy/app/views/layouts/application.html.erb", __dir__))

    assert_includes application_layout, '<html data-theme="rounded">'
    refute File.exist?(
      File.expand_path("dummy/app/views/layouts/recording_studio/default_layout.html.erb", __dir__)
    )
  end

  private

  def assert_github_pins(source, pins)
    normalized = source.gsub(/\s+/, " ")
    pins.each do |gem_name, requirement, repo, tag, loaded|
      pin = %(gem "#{gem_name}", "#{requirement}", github: "#{repo}", tag: "#{tag}")
      pin += ", require: false" if loaded == false
      assert_includes normalized, pin
    end
  end
end
