ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

# Enable Bullet in test to catch N+1 and unused eager loading
begin
  require "bullet"
rescue RuntimeError, LoadError
  # Bullet is optional in this template and may lag behind Active Record releases.
end

if defined?(Bullet) && Bullet.respond_to?(:enable=)
  Bullet.enable        = true
  Bullet.bullet_logger = true
  Bullet.raise         = true   # fail tests on Bullet detections
end

class ActiveSupport::TestCase
  # Run tests in parallel with specified workers
  parallelize(workers: :number_of_processors)

  # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
  fixtures :all

  # Add more helper methods to be used by all tests here...
  def sign_in_admin_as(user)
    post(user_session_path, params: { user: { email: user.email, password: "password" } }); user
  end

  setup    { Bullet.start_request if defined?(Bullet) && Bullet.respond_to?(:start_request) }
  teardown do
    if defined?(Bullet) && Bullet.respond_to?(:end_request)
      Bullet.perform_out_of_channel_notifications if Bullet.respond_to?(:notification?) && Bullet.notification?
      Bullet.end_request
    end
  end
end

class ActionDispatch::IntegrationTest
  setup    { Bullet.start_request if defined?(Bullet) && Bullet.respond_to?(:start_request) }
  teardown do
    if defined?(Bullet) && Bullet.respond_to?(:end_request)
      Bullet.perform_out_of_channel_notifications if Bullet.respond_to?(:notification?) && Bullet.notification?
      Bullet.end_request
    end
  end
end
