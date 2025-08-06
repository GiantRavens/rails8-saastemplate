require "application_system_test_case"

class StaticPagesTest < ApplicationSystemTestCase
  test "visiting the home page" do
    visit root_url
    assert_selector "h1", text: "Welcome to Rails 8 SaaS Template"
    assert_no_browser_errors
  end

  test "visiting the about page" do
    visit about_url
    assert_selector "h1", text: "Pages#about"
    assert_no_browser_errors
  end

  test "visiting the theme page" do
    visit theme_url
    assert_selector "h1", text: "Theme Demonstration"
    assert_no_browser_errors
  end

  test "tailwind styles are being applied" do
    visit root_url
    # Check for a known Tailwind class on a major element
    assert_selector "body.flex.flex-col.min-h-screen", count: 1
    # Check that the compiled stylesheet is included
    assert_selector 'link[href*="tailwind"][rel="stylesheet"]', visible: false
    assert_no_browser_errors
  end

  test "typography styles are applied on the theme page" do
    visit theme_url
    # Check that the Typography section exists
    assert_selector "h2", text: "Typography"

    # Check that an h1 inside the typography section exists
    assert_selector "h1", text: "Title 1"
    assert_no_browser_errors
  end
end
