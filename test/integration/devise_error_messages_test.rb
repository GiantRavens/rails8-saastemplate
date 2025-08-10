require "test_helper"

class DeviseErrorMessagesTest < ActionDispatch::IntegrationTest
  test "displays flash errors on blank sign-up" do
    get new_user_registration_path
    assert_response :success

    post user_registration_path, params: { user: { email: "", password: "", password_confirmation: "" } }

    assert_response :unprocessable_content
    assert_equal "Email can't be blank and Password can't be blank", flash[:alert]
    assert_select "div#error_explanation", 0, "Inline errors should not be displayed"
  end

  test "displays flash errors on blank confirmation resend" do
    get new_user_confirmation_path
    assert_response :success

    post user_confirmation_path, params: { user: { email: "" } }

    assert_response :unprocessable_content
    assert_equal "Email can't be blank", flash[:alert]
    assert_select "div#error_explanation", 0, "Inline errors should not be displayed"
  end

  test "displays flash errors on blank unlock request" do
    get new_user_unlock_path
    assert_response :success

    post user_unlock_path, params: { user: { email: "" } }

    assert_response :unprocessable_content
    assert_equal "Email can't be blank", flash[:alert]
    assert_select "div#error_explanation", 0, "Inline errors should not be displayed"
  end

  test "displays error message on invalid sign-in" do
    get new_user_session_path
    assert_response :success

    post user_session_path, params: { user: { email: "invalid@example.com", password: "wrongpassword" } }

    assert_response :unprocessable_content
    assert_equal "Invalid Email or password.", flash[:alert]
  end

  test "displays flash error on blank password reset request" do
    get new_user_password_path
    assert_response :success

    post user_password_path, params: { user: { email: "" } }

    assert_response :unprocessable_content
    assert_equal "Email can't be blank", flash[:alert]
    assert_select "div#error_explanation", 0, "Inline errors should not be displayed"
  end

  test "displays flash error on invalid password change" do
    user = users(:regular_user)
    token = user.send_reset_password_instructions

    get edit_user_password_path(reset_password_token: token)
    assert_response :success

    put user_password_path, params: {
      user: {
        reset_password_token: token,
        password: "newpassword",
        password_confirmation: "mismatched"
      }
    }

    assert_response :unprocessable_content
    assert_equal "Password confirmation doesn't match Password", flash[:alert]
    assert_select "div#error_explanation", 0, "Inline errors should not be displayed"
  end
end
