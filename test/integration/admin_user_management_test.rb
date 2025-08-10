require "test_helper"

class AdminUserManagementTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = users(:admin_user)
    @regular_user = users(:regular_user)
    sign_in @admin
  end

  test "admin can view the user index page" do
    get admin_users_url
    assert_response :success
    assert_select "h1", "Users"
  end

  test "user index page shows user details and action links" do
    get admin_users_url
    assert_select "td", @regular_user.full_name
    assert_select "td", @regular_user.email
    assert_select "a[href=?]", admin_user_path(@regular_user), text: "View"
    assert_select "a[href=?]", edit_admin_user_path(@regular_user), text: "Edit"
    assert_select "a[data-turbo-method='delete'][href=?]", admin_user_path(@regular_user), text: "Delete"
  end

  test "admin can view a user" do
    get admin_user_url(@regular_user)
    assert_response :success
    assert_select "h1", "User Profile"
  end

  test "admin can edit a user" do
    get edit_admin_user_url(@regular_user)
    assert_response :success
    assert_select "h1", "Edit #{@regular_user.full_name}"
  end

  test "admin can create a new user" do
    assert_difference("User.count", 1) do
      post admin_users_url, params: { user: { firstname: "New", lastname: "User", email: "new@example.com", password: "password", password_confirmation: "password" } }
    end

    new_user = User.find_by(email: "new@example.com")
    assert_redirected_to admin_user_url(new_user)
    follow_redirect!
    assert_select ".alert .alert-description", text: /User was successfully created\./
  end

  test "admin can update a user" do
    patch admin_user_url(@regular_user), params: { user: { firstname: "Updated" } }
    assert_redirected_to admin_user_url(@regular_user)
    @regular_user.reload
    assert_equal "Updated", @regular_user.firstname
  end

  test "admin can delete a user" do
    assert_difference("User.count", -1) do
      delete admin_user_url(@regular_user)
    end

    assert_redirected_to admin_users_url
    follow_redirect!
    assert_select ".alert .alert-description", text: /User was successfully destroyed\./
  end
end
