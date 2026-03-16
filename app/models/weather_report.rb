class WeatherReport < ApplicationRecord
  EARTH_DATA_SOURCE_URL = "https://openweathermap.org".freeze
  MARS_DATA_SOURCE_URL = "https://mars.nasa.gov/msl/weather/".freeze
  KELVIN_OFFSET = 273.15

  belongs_to :global_weather_report, optional: true

  def self.celsius_to_kelvin(celsius)
    return if celsius.blank?

    celsius.to_f + KELVIN_OFFSET
  end

  def self.cardinal_to_bearing(cardinal)
    case cardinal
    when "N"
      0
    when "E"
      90
    when "S"
      180
    when "W"
      270
    else
      0
    end
  end

  def self.placeholder(name:, description:, url:, maximum_temperature: nil, minimum_temperature: nil, wind_speed: nil)
    new(
      description: description,
      name: name,
      maximum_temperature: maximum_temperature,
      minimum_temperature: minimum_temperature,
      wind_speed: wind_speed,
      url: url
    )
  end

  def average_temperature
    return if minimum_temperature.nil? || maximum_temperature.nil?

    (minimum_temperature + maximum_temperature) / 2.0
  end

  def self.build_from_hash(city)
    weather = Array(city["weather"]).first || {}
    coords = city["coord"] || {}
    main = city["main"] || {}
    wind = city["wind"] || {}

    new(
      description: weather["description"].presence || "Unavailable",
      name: city["name"].presence || "Unknown location",
      latitude: coords["lat"],
      longitude: coords["lon"],
      current_temperature: celsius_to_kelvin(main["temp"]),
      maximum_temperature: celsius_to_kelvin(main["temp_max"]),
      minimum_temperature: celsius_to_kelvin(main["temp_min"]),
      wind_speed: wind["speed"].to_f * 1000 / 3600,
      wind_direction: wind["deg"],
      pressure: main["pressure"],
      url: city["id"].present? ? format("https://openweathermap.org/city/%<id>s", id: city["id"]) : EARTH_DATA_SOURCE_URL
    )
  end

  def self.build_from_nasa_feed(json)
    report = Array(JSON.parse(json)["soles"]).first || {}

    new(
      description: report["atmo_opacity"].presence || "Unavailable",
      name: "Curiosity",
      maximum_temperature: celsius_to_kelvin(report["max_temp"]),
      minimum_temperature: celsius_to_kelvin(report["min_temp"]),
      wind_speed: report["wind_speed"].is_a?(Numeric) ? report["wind_speed"] : nil,
      wind_direction: cardinal_to_bearing(report["wind_direction"]),
      pressure: report["pressure"],
      url: MARS_DATA_SOURCE_URL
    )
  end

  def maximum_temperature_celsius
    maximum_temperature && maximum_temperature - KELVIN_OFFSET
  end

  def wind_speed_kmh
    wind_speed && wind_speed / 1000 * 3600
  end

  def map_url
    return unless latitude.present? && longitude.present?

    "https://www.google.com/maps/search/?api=1&query=#{latitude},#{longitude}"
  end
end
