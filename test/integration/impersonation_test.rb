require "test_helper"

class ImpersonationTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = users(:admin_user)
    @user  = users(:regular_user)
    sign_in @admin
  end

  test "admin can impersonate a regular user and then stop" do
    # Start impersonation
    post impersonate_admin_user_path(@user)
    assert_redirected_to root_path
    follow_redirect!

    # Banner visible and shows impersonated identity
    assert_select "body", /Impersonating:/
    assert_select "body", /#{Regexp.escape(@user.email)}/

    # Current user acts as impersonated user on app pages
    get welcome_path
    assert_response :success
    # Navbar no longer shows the literal 'Account' label; it links the avatar to profile edit
    assert_select "nav a[href='#{edit_user_registration_path}']"

    # Admin area is blocked during impersonation (to fully match user experience)
    get admin_root_path
    assert_response :redirect
    follow_redirect!
    assert_select ".alert .alert-description", text: /Admin area is unavailable while impersonating/

    # Stop impersonating
    delete admin_stop_impersonating_path
    assert_redirected_to admin_user_url(@user)
    follow_redirect!

    # No banner; admin identity restored
    assert_select "body", { text: /Impersonating:/, count: 0 }
    assert_select "h1", "User Profile"
  end
end
