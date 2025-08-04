
# development log

## initial setup

Confirming with chruby using Ruby 3.4.4, updated gems, and using Rails 8.0.2

Set up new app:

```
rails new rails8-saastemplate --css=tailwind --database=postgresql
cd rails8-saastemplate
bundle install
rails db:create
```

Build initial pages:

```
rails g controller pages home welcome about theme
```
  - Build navbar
  - Add Tailwind plugins like typography, etc.
