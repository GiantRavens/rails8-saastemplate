require "test_helper"

class AdminAccessTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  setup do
    @admin_user = users(:admin_user) # Assumes you have a fixture for an admin user
    @regular_user = users(:regular_user) # Assumes you have a fixture for a regular user
  end

  test "guest cannot access admin area" do
    get admin_root_url
    assert_redirected_to new_user_session_url
  end

  test "regular user cannot access admin area" do
    sign_in @regular_user
    get admin_root_url
    assert_redirected_to root_url
    assert_equal "You do not have site admin privileges. Contact a site administrator for more information", flash[:alert]
  end

  test "admin user can access admin area" do
    sign_in @admin_user
    get admin_root_url
    assert_response :success
    assert_select "h1", "Admin Dashboard"
  end
end
