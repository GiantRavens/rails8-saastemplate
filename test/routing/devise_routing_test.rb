require "test_helper"

class DeviseRoutingTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "devise signin routes" do
    assert_routing({ path: "signin", method: "get" }, { controller: "devise/sessions", action: "new" })
    assert_routing({ path: "signin", method: "post" }, { controller: "devise/sessions", action: "create" })
  end

  test "devise signout route" do
    assert_routing({ path: "signout", method: "delete" }, { controller: "devise/sessions", action: "destroy" })
  end

  test "devise signup routes" do
    assert_routing({ path: "signup", method: "get" }, { controller: "users/registrations", action: "new" })
    # Devise maps registrations#create to root path when path is ""
    assert_routing({ path: "", method: "post" }, { controller: "users/registrations", action: "create" })
  end

  test "devise profile routes" do
    assert_routing({ path: "profile", method: "get" }, { controller: "users/registrations", action: "edit" })
    # Update routes are at root path
    assert_routing({ path: "", method: "patch" }, { controller: "users/registrations", action: "update" })
    assert_routing({ path: "", method: "put" }, { controller: "users/registrations", action: "update" })
  end

  test "devise password routes" do
    assert_routing({ path: "password/new", method: "get" }, { controller: "users/passwords", action: "new" })
    assert_routing({ path: "password", method: "post" }, { controller: "users/passwords", action: "create" })
    assert_routing({ path: "password/edit", method: "get" }, { controller: "users/passwords", action: "edit" })
    assert_routing({ path: "password", method: "patch" }, { controller: "users/passwords", action: "update" })
    assert_routing({ path: "password", method: "put" }, { controller: "users/passwords", action: "update" })
  end

  test "devise confirmation routes" do
    assert_routing({ path: "confirmation/new", method: "get" }, { controller: "users/confirmations", action: "new" })
    assert_routing({ path: "confirmation", method: "post" }, { controller: "users/confirmations", action: "create" })
    assert_routing({ path: "confirmation", method: "get" }, { controller: "users/confirmations", action: "show" })
  end

  test "devise unlock routes" do
    assert_routing "/unlock/new", controller: "users/unlocks", action: "new"
    assert_routing({ path: "unlock", method: "post" }, { controller: "users/unlocks", action: "create" })
    assert_routing({ path: "unlock", method: "get" }, { controller: "users/unlocks", action: "show" })
  end
end
