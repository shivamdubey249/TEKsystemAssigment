class CreateWeathers < ActiveRecord::Migration[8.0]
  def change
    create_table :weather_forecasts, comment: 'Cached weather forecast data with 30-minute expiration'  do |t|
      t.string :zip_code, null: false
 
      # Temperature data
      t.float :current_temperature, null: false, precision: 10, scale: 2
      t.float :high_temperature, precision: 10, scale: 2
      t.float :low_temperature, precision: 10, scale: 2
      t.json :forecast_data, null: false
 
      t.datetime :retrieved_at, null: false
 
      t.timestamps
    end
 
    add_index :weather_forecasts, :zip_code, name: 'index_weather_forecasts_on_zip_code'
 
    add_index :weather_forecasts, :created_at, name: 'index_weather_forecasts_on_created_at'
 
    add_index :weather_forecasts, [:zip_code, :created_at], 
              name: 'index_weather_forecasts_on_zip_code_and_created_at'
 
    
  end
end

