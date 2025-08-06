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
    assert_routing({ path: "signup", method: "get" }, { controller: "devise/registrations", action: "new" })
    assert_routing({ path: "signup", method: "post" }, { controller: "devise/registrations", action: "create" })
  end

  test "devise profile routes" do
    assert_routing({ path: "profile", method: "get" }, { controller: "devise/registrations", action: "edit" })
    assert_routing({ path: "profile", method: "patch" }, { controller: "devise/registrations", action: "update" })
    assert_routing({ path: "profile", method: "put" }, { controller: "devise/registrations", action: "update" })
  end

  test "devise password routes" do
    assert_routing({ path: "password/new", method: "get" }, { controller: "devise/passwords", action: "new" })
    assert_routing({ path: "password", method: "post" }, { controller: "devise/passwords", action: "create" })
    assert_routing({ path: "password/edit", method: "get" }, { controller: "devise/passwords", action: "edit" })
    assert_routing({ path: "password", method: "patch" }, { controller: "devise/passwords", action: "update" })
    assert_routing({ path: "password", method: "put" }, { controller: "devise/passwords", action: "update" })
  end

  test "devise confirmation routes" do
    assert_routing({ path: "confirmation/new", method: "get" }, { controller: "devise/confirmations", action: "new" })
    assert_routing({ path: "confirmation", method: "post" }, { controller: "devise/confirmations", action: "create" })
    assert_routing({ path: "confirmation", method: "get" }, { controller: "devise/confirmations", action: "show" })
  end

  test "devise unlock routes" do
    assert_routing "/unlock/new", controller: "devise/unlocks", action: "new"
    assert_routing({ path: "unlock", method: "post" }, { controller: "devise/unlocks", action: "create" })
    assert_routing({ path: "unlock", method: "get" }, { controller: "devise/unlocks", action: "show" })
  end
end
