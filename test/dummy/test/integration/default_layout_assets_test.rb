# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class DefaultLayoutAssetsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "home uses default layout, Flatpack alert flash, and layout chrome" do
    user = User.find_or_create_by!(email: "layout-assets@example.com") do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end

    post user_session_path, params: {
      user: { email: user.email, password: "Password123!" }
    }
    follow_redirect!

    assert_response :success
    assert_select "html[lang=en][dir=ltr][data-theme=rounded]", count: 1
    assert_select "body[data-recording-studio-default-layout='true']", count: 1
    assert_includes response.body, "Signed in successfully."
    assert_select "[role='status']", text: /Signed in successfully/
    assert_includes response.body, "toast-success-background-color"
    assert_select "nav.flat-pack-page-nav", count: 1
    assert_includes response.body, "flat_pack/application"
    assert_includes response.body, "flat_pack/variables"
    assert_includes response.body, "/assets/tailwind"
    assert_includes response.body, "@hotwired/turbo-rails"
    refute_includes response.body, "dummy_page_nav"
    refute_includes response.body, "Sign out"
    refute_includes response.body, 'href="/users/sign_out"'
    refute_includes response.body, "/recording_studio_root_switchable/v1/root_switch"
    assert_select "[aria-label='Go back']", count: 1
    assert_select "a[aria-label='Close']", count: 1
  end

  test "devise sign in keeps its layout while still loading Flatpack CSS and JS" do
    get new_user_session_path

    assert_response :success
    refute_includes response.body, "data-recording-studio-default-layout"
    assert_includes response.body, "flat_pack/application"
    assert_includes response.body, "flat_pack/variables"
    assert_includes response.body, "/assets/tailwind"
    assert_includes response.body, "@hotwired/turbo-rails"
    assert_includes response.body, "importmap"
    assert_select "form[action='/users/sign_in']"
  end
end
