require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |driver_options|
    driver_options.add_option("goog:loggingPrefs", { browser: "ALL" })
  end

  private

  def assert_no_browser_errors
    logs = page.driver.browser.logs.get(:browser)
    errors = logs.select { |log| log.level == "SEVERE" }

    return if errors.empty?

    error_messages = errors.map(&:message).join("\n\n")
    flunk "Unexpected browser console errors:\n#{error_messages}"
  end
end
