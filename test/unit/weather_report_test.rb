require 'test_helper'

class WeatherReportTest < ActiveSupport::TestCase
  test "builds a report from openweather data" do
    report = WeatherReport.build_from_hash(
      "name" => "Adelaide",
      "coord" => { "lat" => -34.9, "lon" => 138.6 },
      "main" => { "temp" => 18.0, "temp_max" => 21.0, "temp_min" => 15.0, "pressure" => 1014 },
      "wind" => { "speed" => 5.0, "deg" => 180 },
      "weather" => [{ "description" => "clear sky" }],
      "id" => 2078025
    )

    assert_in_delta 291.15, report.current_temperature, 0.001
    assert_equal "Adelaide", report.name
    assert_equal "https://openweathermap.org/city/2078025", report.url
  end

  test "builds a report from nasa mars feed data" do
    report = WeatherReport.build_from_nasa_feed(
      {
        "soles" => [
          {
            "sol" => "4833",
            "terrestrial_date" => "2026-03-11",
            "min_temp" => "-69",
            "max_temp" => "2",
            "pressure" => "846",
            "wind_speed" => "--",
            "wind_direction" => "--",
            "atmo_opacity" => "Sunny"
          }
        ]
      }.to_json
    )

    assert_equal "Curiosity", report.name
    assert_in_delta 275.15, report.maximum_temperature, 0.001
    assert_in_delta 204.15, report.minimum_temperature, 0.001
    assert_nil report.wind_speed
    assert_equal "https://mars.nasa.gov/msl/weather/", report.url
  end
end
