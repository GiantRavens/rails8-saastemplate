require "test_helper"

class MetadataTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  test "home page has correct title and description" do
    get root_url
    assert_select "title", "Rails 8 SaaS Template | Home"
    assert_select "meta[name=description]", content: "The main landing page for the application."
  end

  test "theme page has correct title and description" do
    get theme_url
    assert_select "title", "Rails 8 SaaS Template | Theme"
    assert_select "meta[name=description]", content: "A showcase of the application's visual theme and components."
  end

  test "about page has correct title and description" do
    get about_url
    assert_select "title", "Rails 8 SaaS Template | About"
    assert_select "meta[name=description]", content: "Information about the application."
  end

  test "welcome page has correct title and description" do
    sign_in users(:regular_user)
    get welcome_url
    assert_select "title", "Rails 8 SaaS Template | Welcome"
    assert_select "meta[name=description]", content: "Welcome to the application."
  end
end
