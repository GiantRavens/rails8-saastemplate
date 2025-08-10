require "test_helper"

class Admin::SessionsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  setup do
    @user = users(:admin_user)
  end

  test "should get new" do
    get new_user_session_url
    assert_response :success
  end

  test "should sign in" do
    sign_in @user
    get admin_root_url
    assert_response :success
  end

  test "should not sign in with wrong credentials" do
    post user_session_url, params: { user: { email: @user.email, password: "SecretWrong1*3" } }
    assert_response :unprocessable_content
    assert_equal "Invalid Email or password.", flash[:alert]
  end

  test "should sign out" do
    sign_in @user
    delete destroy_user_session_url
    assert_redirected_to root_url
  end
end
