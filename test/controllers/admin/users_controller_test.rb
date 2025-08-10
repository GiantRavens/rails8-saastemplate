require "test_helper"

class Admin::UsersControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  setup do
    sign_in users(:admin_user)
    @user = users(:regular_user)
  end

  test "should get index" do
    get admin_users_url
    assert_response :success
  end

  test "should get new" do
    get new_admin_user_url
    assert_response :success
  end

  test "should create user" do
    email = "new_admin_test@example.com"
    assert_difference("User.count") do
      post admin_users_url, params: { user: { firstname: "New", lastname: "User", email: email, password: "password", password_confirmation: "password" } }
    end

    created = User.find_by(email: email)
    assert_redirected_to admin_user_url(created)
  end

  test "should show user" do
    get admin_user_url(@user)
    assert_response :success
  end

  test "should get edit" do
    get edit_admin_user_url(@user)
    assert_response :success
  end

  test "should update user" do
    patch admin_user_url(@user), params: { user: { firstname: "Updated" } }
    assert_redirected_to admin_user_url(@user)
  end

  test "should destroy user" do
    assert_difference("User.count", -1) do
      delete admin_user_url(@user)
    end

    assert_redirected_to admin_users_url
  end
end
