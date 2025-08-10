require "test_helper"

class ApplicationRoutingTest < ActionDispatch::IntegrationTest
  test "pages routes are correctly configured" do
    assert_routing({ path: "/", method: :get }, { controller: "pages", action: "home" })
    assert_routing({ path: "/welcome", method: :get }, { controller: "pages", action: "welcome" })
    assert_routing({ path: "/about", method: :get }, { controller: "pages", action: "about" })
    assert_routing({ path: "/theme", method: :get }, { controller: "pages", action: "theme" })
  end

  test "devise routes are correctly configured" do
    # Sessions
    assert_routing({ path: "/signin", method: :get }, { controller: "devise/sessions", action: "new" })
    assert_routing({ path: "/signin", method: :post }, { controller: "devise/sessions", action: "create" })
    assert_routing({ path: "/signout", method: :delete }, { controller: "devise/sessions", action: "destroy" })

    # Registrations
    assert_routing({ path: "/signup", method: :get }, { controller: "users/registrations", action: "new" })
    # create/update map to root path when path is ""
    assert_routing({ path: "/", method: :post }, { controller: "users/registrations", action: "create" })
    assert_routing({ path: "/profile", method: :get }, { controller: "users/registrations", action: "edit" })
    assert_routing({ path: "/", method: :patch }, { controller: "users/registrations", action: "update" })

    # Passwords
    assert_routing({ path: "/password/new", method: :get }, { controller: "users/passwords", action: "new" })
    assert_routing({ path: "/password", method: :post }, { controller: "users/passwords", action: "create" })
    assert_routing({ path: "/password/edit", method: :get }, { controller: "users/passwords", action: "edit" })
    assert_routing({ path: "/password", method: :patch }, { controller: "users/passwords", action: "update" })

    # Confirmations
    assert_routing({ path: "/confirmation/new", method: :get }, { controller: "users/confirmations", action: "new" })
    assert_routing({ path: "/confirmation", method: :get }, { controller: "users/confirmations", action: "show" })
    assert_routing({ path: "/confirmation", method: :post }, { controller: "users/confirmations", action: "create" })

    # Unlocks
    assert_routing({ path: "/unlock/new", method: :get }, { controller: "users/unlocks", action: "new" })
    assert_routing({ path: "/unlock", method: :get }, { controller: "users/unlocks", action: "show" })
    assert_routing({ path: "/unlock", method: :post }, { controller: "users/unlocks", action: "create" })
  end
end
