require "test_helper"

class MediaVisibilityTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @joe = users(:ordinaryjoe)
    @sue = users(:managersue)
    @app = users(:admin_app)
  end

  # Helper to count rendered cards in the media grid
  def media_count
    assert_select "#media-grid", true, "Media grid should be present"
    # Each card root div has id dom_id(media) and border classes; simplest stable is count direct children
    css_select("#media-grid > div").size
  end
  
  def expected_count_for(user)
    MediaObjectPolicy::Scope.new(user, MediaObject).resolve.count
  end
  
  def assert_has_title(text)
    assert_select "#media-grid .font-medium", text: text
  end
  
  def assert_lacks_title(text)
    assert_select "#media-grid .font-medium", { count: 0, text: text }
  end

  test "regular user sees only their own media" do
    sign_in @joe
    get media_objects_path
    assert_response :success

    assert_equal expected_count_for(@joe), media_count, "Regular user should see only their policy-scoped media"
    # Joe owns private item "Joe Image 2" and should see it
    assert_has_title "Joe Image 2"
  end

  test "org admin sees org media including their own and same-domain users" do
    sign_in @sue
    get media_objects_path
    assert_response :success

    assert_equal expected_count_for(@sue), media_count, "Org admin should see policy-scoped org media"
    # Org admin should NOT see Joe's private item
    assert_lacks_title "Joe Image 2"
  end

  test "app admin sees all media" do
    sign_in @app
    get media_objects_path
    assert_response :success

    assert_equal expected_count_for(@app), media_count, "App admin should see all media"
    # App admin can see private items
    assert_has_title "Joe Image 2"
  end
end
