class GlobalWeatherReport < ApplicationRecord
  has_many :weather_reports, dependent: :nullify

  def self.build_from_hash(cities)
    result = new

    Array(cities).each do |city|
      result.weather_reports << WeatherReport.build_from_hash(city)
    end

    result
  end

  def closest_match_for(reference_report)
    weather_reports.min_by do |report|
      (report.maximum_temperature.to_f - reference_report.maximum_temperature.to_f).abs
    end || WeatherReport.placeholder(
      name: "No matching city",
      description: "No current Earth data is available",
      url: WeatherReport::EARTH_DATA_SOURCE_URL
    )
  end
end
