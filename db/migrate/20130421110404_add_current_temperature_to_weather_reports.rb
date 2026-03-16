class AddCurrentTemperatureToWeatherReports < ActiveRecord::Migration[4.2]
  def change
    add_column :weather_reports, :current_temperature, :float
  end
end
