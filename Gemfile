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
  gem "administration-zero"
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
# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
gem "bcrypt", "~> 3.1.7"
# Use Pagy to add paginated results [https://github.com/ddnexus/pagy]
gem "pagy", github: "ddnexus/pagy"
# Use Ransack to enable the creation of search forms for your application [https://github.com/activerecord-hackery/ransack]
gem "ransack"
gem "simple_form"
# Spreadsheet Architect is a library that allows you to create XLSX, ODS, or CSV spreadsheets super easily [https://github.com/westonganger/spreadsheet_architect]
gem "spreadsheet_architect"
