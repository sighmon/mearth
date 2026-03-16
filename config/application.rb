require_relative "boot"

require "rails/all"

Bundler.require(*Rails.groups)

module Mearth
  class Application < Rails::Application
    config.load_defaults 8.1

    config.time_zone = "UTC"
    config.filter_parameters += %i[ password secret token api_key ]
  end
end
