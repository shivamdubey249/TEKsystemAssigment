require 'rails_helper'

RSpec.describe WeatherForecast, type: :model do
  describe 'validations' do
    subject { build(:weather_forecast) }

    it { is_expected.to validate_presence_of(:zip_code) }
    it { is_expected.to validate_presence_of(:current_temperature) }
    it { is_expected.to validate_presence_of(:forecast_data) }
    it { is_expected.to validate_presence_of(:retrieved_at) }

    it 'validates zip code format' do
      forecast = build(:weather_forecast, zip_code: '123')
      expect(forecast).not_to be_valid
      expect(forecast.errors[:zip_code]).to include('must be a valid 5-digit zip code')
    end

    it 'validates temperature is numeric' do
      forecast = build(:weather_forecast, current_temperature: 'not a number')
      expect(forecast).not_to be_valid
      expect(forecast.errors[:current_temperature]).to be_present
    end
  end

  describe 'callbacks' do
    it 'normalizes zip code before saving' do
      forecast = create(:weather_forecast, zip_code: '  94105  ')
      expect(forecast.zip_code).to eq('94105')
    end
  end

  describe 'scopes' do
    before do
      # Create fresh forecast
      @fresh_forecast = create(:weather_forecast, created_at: 10.minutes.ago)
      
      # Create expired forecast
      @expired_forecast = create(:weather_forecast, zip_code: '90210', created_at: 35.minutes.ago)
    end

    describe '.not_expired' do
      it 'returns only non-expired forecasts' do
        results = WeatherForecast.not_expired
        expect(results).to include(@fresh_forecast)
        expect(results).not_to include(@expired_forecast)
      end
    end

    describe '.expired' do
      it 'returns only expired forecasts' do
        results = WeatherForecast.expired
        expect(results).to include(@expired_forecast)
        expect(results).not_to include(@fresh_forecast)
      end
    end

    describe '.by_zip_code' do
      it 'filters by zip code' do
        results = WeatherForecast.by_zip_code('94105')
        expect(results).to include(@fresh_forecast)
        expect(results).not_to include(@expired_forecast)
      end
    end
  end

  describe '.find_cached' do
    context 'when valid cache exists' do
      it 'returns the cached forecast' do
        cached = create(:weather_forecast, zip_code: '94105', created_at: 15.minutes.ago)
        
        result = WeatherForecast.find_cached('94105')
        
        expect(result).to eq(cached)
      end
    end

    context 'when cache is expired' do
      it 'returns nil' do
        create(:weather_forecast, zip_code: '94105', created_at: 35.minutes.ago)
        
        result = WeatherForecast.find_cached('94105')
        
        expect(result).to be_nil
      end
    end

    context 'when no cache exists' do
      it 'returns nil' do
        result = WeatherForecast.find_cached('99999')
        expect(result).to be_nil
      end
    end

    context 'with multiple forecasts for same zip code' do
      it 'returns the most recent one' do
        older = create(:weather_forecast, zip_code: '94105', created_at: 20.minutes.ago)
        newer = create(:weather_forecast, zip_code: '94105', created_at: 5.minutes.ago)
        
        result = WeatherForecast.find_cached('94105')
        
        expect(result).to eq(newer)
      end
    end
  end

  describe '.fetch_cached_or_new' do
    context 'when valid cache exists' do
      it 'returns cached forecast with from_cache: true' do
        cached = create(:weather_forecast, zip_code: '94105', created_at: 15.minutes.ago)
        
        result = WeatherForecast.fetch_cached_or_new('94105')
        
        expect(result[:forecast]).to eq(cached)
        expect(result[:from_cache]).to be true
      end
    end

    context 'when cache is expired' do
      it 'fetches fresh forecast' do
        allow(WeatherService).to receive_message_chain(:new, :get_forecast).and_return(
          {
            current_temperature: 72.5,
            high_temperature: 78.0,
            low_temperature: 65.0,
            forecast_data: { current_temperature: 72.5 }
          }
        )
        
        result = WeatherForecast.fetch_cached_or_new('94105')
        
        expect(result[:from_cache]).to be false
      end
    end

    context 'when API call fails' do
      it 'raises WeatherForecastError' do
        allow(WeatherService).to receive_message_chain(:new, :get_forecast)
          .and_raise(WeatherService::APIError, 'API error')
        
        expect {
          WeatherForecast.fetch_cached_or_new('invalid')
        }.to raise_error(WeatherForecastError)
      end
    end
  end

  describe '#cached?' do
    context 'when forecast is fresh' do
      it 'returns true' do
        forecast = create(:weather_forecast, created_at: 10.minutes.ago)
        expect(forecast.cached?).to be true
      end
    end

    context 'when forecast is expired' do
      it 'returns false' do
        forecast = create(:weather_forecast, created_at: 35.minutes.ago)
        expect(forecast.cached?).to be false
      end
    end
  end

  describe '#cache_expires_in' do
    it 'returns remaining cache time in seconds' do
      forecast = create(:weather_forecast, created_at: 10.minutes.ago)
      remaining = forecast.cache_expires_in
      
      # Should be approximately 20 minutes (1200 seconds)
      expect(remaining).to be_between(1195, 1205)
    end

    it 'returns 0 if expired' do
      forecast = create(:weather_forecast, created_at: 35.minutes.ago)
      expect(forecast.cache_expires_in).to be_zero
    end
  end

  describe '.cleanup_expired_cache' do
    it 'deletes expired forecasts' do
      expired = create(:weather_forecast, created_at: 35.minutes.ago)
      fresh = create(:weather_forecast, zip_code: '90210', created_at: 10.minutes.ago)
      
      count = WeatherForecast.cleanup_expired_cache
      
      expect(count).to eq(1)
      expect { expired.reload }.to raise_error(ActiveRecord::RecordNotFound)
      expect { fresh.reload }.not_to raise_error
    end
  end
end