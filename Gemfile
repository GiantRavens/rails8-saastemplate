source "https://rubygems.org"

# ruby version
ruby(File.read(".ruby-version").strip.sub(/^ruby-/, "")) if File.exist?(".ruby-version")

# core rails
gem "rails", "~> 8.1.1"
gem "solid_cache"
gem "solid_queue"
gem "solid_cable"
gem "bootsnap", require: false

# database
gem "pg", "~> 1.1"
gem "uuid7"

# authentication and security
gem "devise"
gem "bcrypt", "~> 3.1.7"
gem "pundit"

# admin
gem "administration-zero"
gem "spreadsheet_architect"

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

# media processing
gem "image_processing", "~> 1.2"
gem "mini_magick"
gem "mini_exiftool"

# development helpers and presentation
gem "simple_form"
gem "pagy", github: "ddnexus/pagy"
gem "ransack"
gem "jbuilder"
gem "rouge", "~> 4.3"

group :development, :test do
  gem "debug", platforms: %i[ mri mingw mswin x64_mingw ], require: "debug/prelude"
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem 'bullet', require: false
end

group :development do
  gem 'rack-mini-profiler'
  gem "web-console"
  gem "htmlbeautifier"
  gem "rails_live_reload"
  gem "sidekiq"
end

group :test do
  gem "capybara"
  gem "simplecov", require: false
  gem "selenium-webdriver"
end

# deployment
gem "kamal", require: false
