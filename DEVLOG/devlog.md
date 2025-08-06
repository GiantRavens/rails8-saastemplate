
# development log

## initial setup

Confirming with chruby using Ruby 3.4.4, updated gems, and using Rails 8.0.2

Set up new app:

```sh
rails new rails8-saastemplate --css=tailwind --database=postgresql
cd rails8-saastemplate
bundle install
rails db:create
```

Build initial pages:

```sh
rails g controller pages home welcome about theme
```

- Build navbar
- Add Tailwind plugins like typography, etc.

## 2025-08-05: Live Reload and Favicon Setup

- **Live Reload**: Replaced `guard` and `guard-livereload` with the `rails_live_reload` gem for a simpler, more integrated development experience. This involved:
  - Updating the `Gemfile` to remove old gems and add the new one.
  - Deleting the `Guardfile`.
  - Running `bundle install` to update dependencies.
  - Resolving initial configuration issues by removing an unnecessary initializer.

- **Test Suite Fixes**: Addressed and fixed all failing tests that arose after the dependency changes.
  - Corrected page titles in views to match metadata test expectations.
  - Updated controller tests to use correct URL helpers (`root_url`, `about_url`, etc.), aligning them with `config/routes.rb`.

- **Favicon Strategy**: Implemented a robust, cross-browser favicon setup.
  - Moved all favicon assets from the `public` directory into the `app/assets/images` directory.
  - Updated `app/views/layouts/application.html.erb` to use the `asset_path` helper, leveraging the asset pipeline for cache-busting.
  - This resolved issues with browsers aggressively caching old favicons.

## 2025-08-06: Resolved LiveReload Connection Issues

- **Problem**: Despite having `rails_live_reload` installed and configured, the browser console showed a persistent "Failed to load resource" error for `livereload.js`, preventing the feature from working.
- **Troubleshooting**:
  - Initially suspected Content Security Policy (CSP) issues and added rules to `config/environments/development.rb` to allow connections to the LiveReload server. This did not solve the problem.
  - Attempted a full reinstallation of the `rails_live_reload` gem, including removing the initializer and the custom CSP rules to start from a clean slate.
- **Solution**: The root cause was a manually added `<script>` tag for `livereload.js` in `app/views/layouts/application.html.erb`. This conflicted with the gem's automatic script injection mechanism.
  - **Fix**: Removed the hardcoded script tag from the layout file, allowing the `rails_live_reload` middleware to handle the injection correctly.
- **Outcome**: LiveReload now functions as expected, automatically refreshing the page when view or asset files are changed.
