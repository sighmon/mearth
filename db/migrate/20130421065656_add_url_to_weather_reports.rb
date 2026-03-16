class AddUrlToWeatherReports < ActiveRecord::Migration[4.2]
  def change
    add_column :weather_reports, :url, :string
  end
end
