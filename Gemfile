# Gemfile
source "https://rubygems.org"

ruby "4.0.3"

gem "rails", "~> 8.1.3"
gem "sqlite3", "~> 2.9"
gem "puma", ">= 5.0"
gem "bootsnap", require: false
gem "jwt"
gem "rack-attack"

group :development, :test do
  gem "debug", platforms: %i[ mri ]
  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "faker"
end

group :test do
  gem "shoulda-matchers"
  gem "webmock"
  gem "vcr"
  gem "simplecov"
end