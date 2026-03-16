require 'test_helper'

class GlobalWeatherReportTest < ActiveSupport::TestCase
  test "selects closest report by temperature" do
    mars = WeatherReport.new(maximum_temperature: WeatherReport.celsius_to_kelvin(-20))
    report = GlobalWeatherReport.build_from_hash(
      [
        {
          "name" => "Cold City",
          "coord" => { "lat" => 1, "lon" => 1 },
          "main" => { "temp" => -30, "temp_max" => -30, "temp_min" => -35, "pressure" => 1000 },
          "wind" => { "speed" => 1.0, "deg" => 10 },
          "weather" => [{ "description" => "snow" }],
          "id" => 1
        },
        {
          "name" => "Closer City",
          "coord" => { "lat" => 2, "lon" => 2 },
          "main" => { "temp" => -21, "temp_max" => -21, "temp_min" => -25, "pressure" => 1000 },
          "wind" => { "speed" => 1.0, "deg" => 20 },
          "weather" => [{ "description" => "clear" }],
          "id" => 2
        }
      ]
    )

    assert_equal "Closer City", report.closest_match_for(mars).name
  end
end
