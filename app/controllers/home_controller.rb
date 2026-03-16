require "open-uri"
require "digest"
require "erb"
require "yaml"

class HomeController < ApplicationController
  MARS_FALLBACK_JSON = {
    soles: [
      {
        terrestrial_date: "2026-03-11",
        sol: 4833,
        ls: 241,
        min_temp: -69,
        max_temp: 2,
        pressure: 846,
        pressure_string: "Higher",
        abs_humidity: "--",
        wind_speed: "--",
        wind_direction: "--",
        atmo_opacity: "Sunny",
        season: "Month 9",
        sunrise: "05:36",
        sunset: "17:51"
      }
    ]
  }.to_json.freeze

  MARS_DATA_URL = "https://mars.nasa.gov/rss/api/?feed=weather&category=msl&feedtype=json".freeze
  OPENWEATHER_CURRENT_URL = "https://api.openweathermap.org/data/2.5/weather?lat=%<latitude>s&lon=%<longitude>s&units=metric&appid=%<api_key>s".freeze
  OPENWEATHER_LOCAL_URL = "https://api.openweathermap.org/data/2.5/weather?lat=%<latitude>s&lon=%<longitude>s&units=metric&appid=%<api_key>s".freeze
  MARS_DATA_SOURCE_URL = "https://mars.nasa.gov/msl/weather/".freeze
  EARTH_DATA_SOURCE_URL = "https://openweathermap.org".freeze
  WORLD_CITIES = [
    { name: "Reykjavik", latitude: 64.1466, longitude: -21.9426 },
    { name: "Nuuk", latitude: 64.1835, longitude: -51.7216 },
    { name: "Anchorage", latitude: 61.2181, longitude: -149.9003 },
    { name: "New York", latitude: 40.7128, longitude: -74.0060 },
    { name: "Mexico City", latitude: 19.4326, longitude: -99.1332 },
    { name: "Lima", latitude: -12.0464, longitude: -77.0428 },
    { name: "Buenos Aires", latitude: -34.6037, longitude: -58.3816 },
    { name: "Sao Paulo", latitude: -23.5558, longitude: -46.6396 },
    { name: "Cape Town", latitude: -33.9249, longitude: 18.4241 },
    { name: "Nairobi", latitude: -1.2864, longitude: 36.8172 },
    { name: "Cairo", latitude: 30.0444, longitude: 31.2357 },
    { name: "Athens", latitude: 37.9838, longitude: 23.7275 },
    { name: "Moscow", latitude: 55.7558, longitude: 37.6173 },
    { name: "Dubai", latitude: 25.2048, longitude: 55.2708 },
    { name: "Mumbai", latitude: 19.0760, longitude: 72.8777 },
    { name: "Singapore", latitude: 1.3521, longitude: 103.8198 },
    { name: "Perth", latitude: -31.9505, longitude: 115.8605 },
    { name: "Adelaide", latitude: -34.9285, longitude: 138.6007 },
    { name: "Tokyo", latitude: 35.6762, longitude: 139.6503 },
    { name: "Ushuaia", latitude: -54.8019, longitude: -68.3030 }
  ].freeze

  def index
    set_page_metadata
    @local_wx = WeatherReport.placeholder(
      name: "Locating you...",
      description: "Waiting for browser location",
      url: EARTH_DATA_SOURCE_URL
    )
    @mars_wx = WeatherReport.build_from_nasa_feed(fetch_mars_weather)
    global_report = GlobalWeatherReport.build_from_hash(fetch_city_weather.fetch("list", []))
    @closest_wx = global_report.closest_match_for(@mars_wx)
  rescue StandardError => error
    Rails.logger.warn("Unable to build weather comparison: #{error.class}: #{error.message}")
    @mars_wx ||= WeatherReport.placeholder(name: "Curiosity", description: "Mars feed unavailable", url: MARS_DATA_SOURCE_URL)
    @closest_wx ||= WeatherReport.placeholder(name: "Earth data unavailable", description: "OpenWeather is unavailable", url: EARTH_DATA_SOURCE_URL)
  end

  def localwx
    @local_wx =
      if params[:latitude].present? && params[:longitude].present?
        WeatherReport.build_from_hash(fetch_local_weather(params[:latitude], params[:longitude]))
      else
        WeatherReport.placeholder(
          name: "Share your location",
          description: "Allow location access to compare your weather with Mars",
          url: EARTH_DATA_SOURCE_URL
        )
      end

    render partial: "wx", locals: { wx: @local_wx, name: "local", display_name: "Local" }
  rescue StandardError => error
    Rails.logger.warn("Unable to fetch local weather: #{error.class}: #{error.message}")
    fallback = WeatherReport.placeholder(
      name: "Location unavailable",
      description: "Live local weather could not be loaded",
      url: EARTH_DATA_SOURCE_URL
    )
    render partial: "wx", locals: { wx: fallback, name: "local", display_name: "Local" }
  end

  private

  def set_page_metadata
    @page_title = "Where on Earth is the temperature similar to Mars?"
    @page_description = "A 2013 NASA Space Apps Challenge comparing Mars weather with similar places on Earth."
    @page_keywords = "mearth, mars, earth, weather, nasa, space apps, curiosity, rover"
    @page_canonical = root_url
  end

  def fetch_mars_weather
    fetch_body("mars_wx", MARS_DATA_URL, fallback: MARS_FALLBACK_JSON)
  end

  def fetch_city_weather
    api_key = weather_api_key
    return { "list" => [] } if api_key.empty?

    cache_key = "cities_wx:v2:#{Digest::SHA256.hexdigest(api_key)[0, 12]}"
    city_reports = Rails.cache.read(cache_key)

    unless city_reports.present?
      city_reports = WORLD_CITIES.filter_map do |city|
        fetch_world_city_weather(city, api_key)
      rescue StandardError => error
        Rails.logger.warn("Unable to fetch weather for #{city[:name]}: #{error.class}: #{error.message}")
        nil
      end

      Rails.cache.write(cache_key, city_reports, expires_in: 10.minutes) if city_reports.any?
    end

    { "list" => city_reports }
  end

  def fetch_local_weather(latitude, longitude)
    api_key = weather_api_key
    raise "OPENWEATHERMAP_API is not configured" if api_key.empty?

    url = format(OPENWEATHER_LOCAL_URL, latitude: latitude, longitude: longitude, api_key: api_key)
    JSON.parse(fetch_body("local_wx:#{latitude}:#{longitude}", url))
  end

  def fetch_world_city_weather(city, api_key)
    url = format(
      OPENWEATHER_CURRENT_URL,
      latitude: city[:latitude],
      longitude: city[:longitude],
      api_key: api_key
    )

    data = JSON.parse(fetch_body("city_wx:#{city[:name]}", url))
    data["name"] = city[:name] if data["name"].blank?
    data
  end

  def weather_api_key
    ENV["OPENWEATHERMAP_API_KEY"].presence ||
      ENV["OPENWEATHERMAP_API"].presence ||
      local_application_config["OPENWEATHERMAP_API_KEY"].presence ||
      local_application_config["OPENWEATHERMAP_API"].presence ||
      ""
  end

  def local_application_config
    @local_application_config ||= begin
      path = Rails.root.join("config/application.yml")
      if path.exist?
        YAML.safe_load(ERB.new(path.read).result, aliases: true) || {}
      else
        {}
      end
    rescue StandardError => error
      Rails.logger.warn("Unable to load config/application.yml: #{error.class}: #{error.message}")
      {}
    end
  end

  def fetch_body(cache_key, url, fallback: nil)
    Rails.cache.fetch(cache_key, expires_in: 5.minutes) do
      URI.open(url, read_timeout: 5).read
    end
  rescue StandardError
    raise if fallback.nil?

    fallback
  end

end
