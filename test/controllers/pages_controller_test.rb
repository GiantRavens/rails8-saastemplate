require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  test "should get home" do
    get root_url
    assert_response :success
  end

  test "should get welcome" do
    sign_in users(:regular_user)
    get welcome_url
    assert_response :success
  end

  test "should get about" do
    get about_url
    assert_response :success
  end

  test "should get theme" do
    get theme_url
    assert_response :success
  end
end
