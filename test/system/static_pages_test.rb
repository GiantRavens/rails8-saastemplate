require "application_system_test_case"

class StaticPagesTest < ApplicationSystemTestCase
  test "visiting the home page" do
    visit root_url
    assert_selector "h1", text: "Pages#home"
  end

  test "visiting the about page" do
    visit about_url
    assert_selector "h1", text: "Pages#about"
  end

  test "visiting the theme page" do
    visit theme_url
    assert_selector "h1", text: "Pages#theme"
  end

  test "tailwind styles are being applied" do
    visit root_url
    # Check for a known Tailwind class on a major element
    assert_selector "body.flex.flex-col.min-h-screen", count: 1
    # Check that the compiled stylesheet is included
    assert_selector 'link[href*="tailwind"][rel="stylesheet"]', visible: false
  end

  test "typography plugin styles are applied on the theme page" do
    visit theme_url
    # Check that the 'prose' container exists
    assert_selector "div.prose", count: 1

    # Check that an h1 inside the prose container exists
    within("div.prose") do
      assert_selector "h1", text: "Title 1"
    end
  end
end
