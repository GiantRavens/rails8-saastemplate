source "https://rubygems.org"
ruby   "3.4.4"

# core rails
gem "rails", "~> 8.0.2"
gem "solid_cache"
gem "solid_queue"
gem "solid_cable"
gem "bootsnap", require: false

# database
gem "pg", "~> 1.1"
gem "uuid7"

# authentication
gem "devise"

# server
gem "puma", ">= 5.0"
gem "turbo-rails"
gem "thruster", require: false

# asset pipeline
gem "propshaft"
gem "importmap-rails"
gem "tailwindcss-rails"
gem "stimulus-rails"
gem "rails_icons"

# storage
# gem "image_processing", "~> 1.2"

# JSON
gem "jbuilder"

# deployment
gem "kamal", require: false

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
end

group :development do
  gem "web-console"
  gem "htmlbeautifier"
  gem "rails_live_reload"
end

group :test do
  gem "capybara"
  gem "simplecov", require: false
  gem "selenium-webdriver"
end

# Use the Puma web server in production
