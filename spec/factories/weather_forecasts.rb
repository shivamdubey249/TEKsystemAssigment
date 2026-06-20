# spec/factories/weather_forecasts.rb
#
# FactoryBot Factory for WeatherForecast Model
#
# Provides test data generation for weather forecast records
# Used in model, controller, and integration tests

FactoryBot.define do
  factory :weather_forecast do
    # Required fields
    zip_code { '94105' }
    current_temperature { 72.5 }
    high_temperature { 78.0 }
    low_temperature { 65.0 }
    retrieved_at { Time.current }

    # Complete forecast data structure
    forecast_data do
      {
        location: 'San Francisco',
        state: 'California',
        country: 'United States',
        latitude: 37.7749,
        longitude: -122.4194,
        timezone: 'America/Los_Angeles',
        
        current_temperature: 72.5,
        current_condition: 'Mostly clear',
        
        high_temperature: 78.0,
        low_temperature: 65.0,
        
        extended_forecast: [
          {
            date: Date.today.to_s,
            high: 78.0,
            low: 65.0,
            condition: 'Mostly clear'
          },
          {
            date: (Date.today + 1).to_s,
            high: 76.0,
            low: 63.0,
            condition: 'Partly cloudy'
          },
          {
            date: (Date.today + 2).to_s,
            high: 74.0,
            low: 61.0,
            condition: 'Overcast'
          },
          {
            date: (Date.today + 3).to_s,
            high: 72.0,
            low: 60.0,
            condition: 'Rainy'
          },
          {
            date: (Date.today + 4).to_s,
            high: 75.0,
            low: 62.0,
            condition: 'Partly cloudy'
          },
          {
            date: (Date.today + 5).to_s,
            high: 80.0,
            low: 66.0,
            condition: 'Clear sky'
          },
          {
            date: (Date.today + 6).to_s,
            high: 82.0,
            low: 68.0,
            condition: 'Clear sky'
          }
        ]
      }
    end

    # Traits for different scenarios

    # Fresh forecast (just retrieved)
    trait :fresh do
      created_at { 5.minutes.ago }
    end

    # Recently cached forecast
    trait :cached do
      created_at { 15.minutes.ago }
    end

    # About to expire
    trait :expiring_soon do
      created_at { 28.minutes.ago }
    end

    # Expired forecast
    trait :expired do
      created_at { 35.minutes.ago }
    end

    # Rainy forecast
    trait :rainy do
      current_temperature { 65.0 }
      forecast_data do
        {
          location: 'Seattle',
          state: 'Washington',
          country: 'United States',
          latitude: 47.6062,
          longitude: -122.3321,
          timezone: 'America/Los_Angeles',
          current_temperature: 65.0,
          current_condition: 'Rainy',
          high_temperature: 68.0,
          low_temperature: 60.0,
          extended_forecast: Array(0..6).map do |i|
            {
              date: (Date.today + i).to_s,
              high: 68.0,
              low: 60.0,
              condition: 'Rainy'
            }
          end
        }
      end
    end

    # Hot forecast
    trait :hot do
      current_temperature { 95.0 }
      high_temperature { 105.0 }
      low_temperature { 88.0 }
      forecast_data do
        {
          location: 'Phoenix',
          state: 'Arizona',
          country: 'United States',
          latitude: 33.4484,
          longitude: -112.0742,
          timezone: 'America/Phoenix',
          current_temperature: 95.0,
          current_condition: 'Clear sky',
          high_temperature: 105.0,
          low_temperature: 88.0,
          extended_forecast: Array(0..6).map do |i|
            {
              date: (Date.today + i).to_s,
              high: 105.0,
              low: 88.0,
              condition: 'Clear sky'
            }
          end
        }
      end
    end

    # Cold forecast
    trait :cold do
      current_temperature { 25.0 }
      high_temperature { 32.0 }
      low_temperature { 15.0 }
      forecast_data do
        {
          location: 'Minneapolis',
          state: 'Minnesota',
          country: 'United States',
          latitude: 44.9778,
          longitude: -93.2650,
          timezone: 'America/Chicago',
          current_temperature: 25.0,
          current_condition: 'Snowy',
          high_temperature: 32.0,
          low_temperature: 15.0,
          extended_forecast: Array(0..6).map do |i|
            {
              date: (Date.today + i).to_s,
              high: 32.0,
              low: 15.0,
              condition: 'Snowy'
            }
          end
        }
      end
    end

    # Different zip code
    trait :denver do
      zip_code { '80202' }
      forecast_data do
        {
          location: 'Denver',
          state: 'Colorado',
          country: 'United States',
          latitude: 39.7392,
          longitude: -104.9903,
          timezone: 'America/Denver',
          current_temperature: 68.0,
          current_condition: 'Clear sky',
          high_temperature: 75.0,
          low_temperature: 58.0,
          extended_forecast: Array(0..6).map do |i|
            {
              date: (Date.today + i).to_s,
              high: 75.0,
              low: 58.0,
              condition: 'Clear sky'
            }
          end
        }
      end
    end
  end
end