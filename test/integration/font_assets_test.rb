require "test_helper"

class FontAssetsTest < ActionDispatch::IntegrationTest
  test "SF Pro Display regular font file exists and is accessible" do
    font_path = Rails.application.assets.load_path.find("sf-pro-display_regular.woff2")
    assert font_path, "SF Pro Display regular font file should exist in assets"
    
    # Test that the asset path helper works
    asset_url = ActionController::Base.helpers.asset_path('sf-pro-display_regular.woff2')
    assert asset_url.present?, "Asset path helper should return a valid path"
    assert asset_url.include?('sf-pro-display_regular'), "Asset URL should contain the font filename"
  end

  test "SF Pro Display medium font file exists and is accessible" do
    font_path = Rails.application.assets.load_path.find("sf-pro-display_medium.woff2")
    assert font_path, "SF Pro Display medium font file should exist in assets"
    
    asset_url = ActionController::Base.helpers.asset_path('sf-pro-display_medium.woff2')
    assert asset_url.present?, "Asset path helper should return a valid path"
    assert asset_url.include?('sf-pro-display_medium'), "Asset URL should contain the font filename"
  end

  test "SF Pro Text regular font file exists and is accessible" do
    font_path = Rails.application.assets.load_path.find("sf-pro-text_regular.woff2")
    assert font_path, "SF Pro Text regular font file should exist in assets"
    
    asset_url = ActionController::Base.helpers.asset_path('sf-pro-text_regular.woff2')
    assert asset_url.present?, "Asset path helper should return a valid path"
    assert asset_url.include?('sf-pro-text_regular'), "Asset URL should contain the font filename"
  end

  test "Outfit regular font file exists and is accessible" do
    font_path = Rails.application.assets.load_path.find("outfit-regular.woff2")
    assert font_path, "Outfit regular font file should exist in assets"
    
    asset_url = ActionController::Base.helpers.asset_path('outfit-regular.woff2')
    assert asset_url.present?, "Asset path helper should return a valid path"
    assert asset_url.include?('outfit-regular'), "Asset URL should contain the font filename"
  end

  test "font assets are served correctly via HTTP" do
    # Test that we can actually request the font files
    sf_pro_url = ActionController::Base.helpers.asset_path('sf-pro-display_regular.woff2')
    get sf_pro_url
    assert_response :success
    assert_equal 'font/woff2', response.content_type
    
    outfit_url = ActionController::Base.helpers.asset_path('outfit-regular.woff2')
    get outfit_url
    assert_response :success
    assert_equal 'font/woff2', response.content_type
  end

  test "home page loads without font 404 errors" do
    get root_path
    assert_response :success
    
    # Check that the application.css is loaded
    assert_select 'link[href*="application"][rel="stylesheet"]'
    
    # Check that font preload links are present
    assert_select 'link[rel="preload"][as="font"]', minimum: 1
    
    # Verify that font preload links contain our font files
    assert_select 'link[href*="outfit-regular"][rel="preload"]'
    assert_select 'link[href*="sf-pro-display_regular"][rel="preload"]'
  end
end
