source "https://rubygems.org"

ruby ">= 3.2.0"

gem "rails", "~> 8.1.2"
gem "bootsnap", require: false
gem "nokogiri"
gem "propshaft"
gem "puma", ">= 6.4"
gem "tzinfo-data", platforms: %i[ mingw mswin x64_mingw jruby ]

group :development, :test do
  gem "debug", platforms: %i[ mri mingw mswin x64_mingw ]
end

group :development do
  gem "web-console"
end

group :production do
  gem "pg", ">= 1.5"
end

group :test do
  gem "minitest", "~> 5.25"
end

group :development, :test do
  gem "sqlite3", ">= 1.7"
end
