source 'https://rubygems.org'

gemspec

gem 'activerecord', "~> #{ENV.fetch('RAILS_VERSION', '8.1')}.0", require: false
gem 'json', '< 3' if ENV['RAILS_VERSION'] == '8.0' # Rails 8.0 passes an option that json 3 removed.
gem 'devise', '~> 5.0', require: false
gem 'doorkeeper', '~> 6.0', require: false
gem 'sqlite3', '~> 2.0', require: false

gem 'rake', '~> 13.0'
gem 'rspec-rails', '~> 8.0'
gem 'rubocop', '~> 1.86.2' # Newer versions enable more Airbnb rules, which the code doesn't follow yet.
gem 'rubocop-airbnb', require: false
gem 'rubocop-capybara', '~> 2.22.0', require: false # Airbnb 8.1 uses the pre-2.23 cop name.
gem 'rubocop-rails', '~> 2.35'
