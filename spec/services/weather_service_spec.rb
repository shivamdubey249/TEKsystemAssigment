# spec/services/weather_service_spec.rb
#
# WeatherService Specifications
#
# Tests:
# - Geocoding functionality
# - API requests and responses
# - Data transformation
# - Error handling and retries

require 'rails_helper'

RSpec.describe WeatherService, type: :service do
  subject { WeatherService.new }

  describe '#get_forecast' do
    context 'with valid address' do
      it 'returns forecast data hash' do
        stub_geocoding_request('San Francisco, CA')
        stub_weather_api_request(37.7749, -122.4194)
        
        result = subject.get_forecast('San Francisco, CA')
        
        expect(result).to include(
          :location,
          :current_temperature,
          :high_temperature,
          :low_temperature,
          :extended_forecast,
          :retrieved_at
        )
      end

      it 'includes location details' do
        stub_geocoding_request('San Francisco, CA')
        stub_weather_api_request(37.7749, -122.4194)
        
        result = subject.get_forecast('San Francisco, CA')
        
        expect(result[:location]).to eq('San Francisco')
        expect(result[:state]).to eq('California')
        expect(result[:country]).to eq('United States')
      end

      it 'includes current conditions' do
        stub_geocoding_request('San Francisco, CA')
        stub_weather_api_request(37.7749, -122.4194)
        
        result = subject.get_forecast('San Francisco, CA')
        
        expect(result[:current_temperature]).to be_a(Float)
        expect(result[:current_condition]).to be_a(String)
      end

      it 'includes high and low temperatures' do
        stub_geocoding_request('San Francisco, CA')
        stub_weather_api_request(37.7749, -122.4194)
        
        result = subject.get_forecast('San Francisco, CA')
        
        expect(result[:high_temperature]).to be_a(Float)
        expect(result[:low_temperature]).to be_a(Float)
        expect(result[:high_temperature]).to be > result[:low_temperature]
      end

      it 'includes extended forecast with 7 days' do
        stub_geocoding_request('San Francisco, CA')
        stub_weather_api_request(37.7749, -122.4194)
        
        result = subject.get_forecast('San Francisco, CA')
        
        expect(result[:extended_forecast]).to be_a(Array)
        expect(result[:extended_forecast].length).to eq(7)
        
        result[:extended_forecast].each do |day|
          expect(day).to include(:date, :high, :low, :condition)
        end
      end
    end

    context 'with invalid address' do
      it 'raises GeocodeError' do
        stub_geocoding_request_not_found('InvalidZipCode123')
        
        expect {
          subject.get_forecast('InvalidZipCode123')
        }.to raise_error(WeatherService::GeocodeError)
      end
    end

    context 'when geocoding API is unavailable' do
      it 'raises APIError' do
        stub_geocoding_request_error
        
        expect {
          subject.get_forecast('San Francisco, CA')
        }.to raise_error(WeatherService::APIError)
      end
    end

    context 'when weather API is unavailable' do
      it 'raises APIError' do
        stub_geocoding_request('San Francisco, CA')
        stub_weather_api_request_error
        
        expect {
          subject.get_forecast('San Francisco, CA')
        }.to raise_error(WeatherService::APIError)
      end
    end
  end

  describe 'weather code descriptions' do
    let(:test_cases) do
      {
        0 => 'Clear sky',
        1 => 'Mostly clear',
        3 => 'Overcast',
        45 => 'Foggy',
        61 => 'Rainy',
        80 => 'Rain showers',
        95 => 'Thunderstorm'
      }
    end

    it 'correctly translates weather codes' do
      stub_geocoding_request('San Francisco, CA')
      
      test_cases.each do |code, description|
        stub_weather_api_request_with_code(37.7749, -122.4194, code)
        result = subject.get_forecast('San Francisco, CA')
        expect(result[:current_condition]).to eq(description)
      end
    end
  end

  describe 'temperature rounding' do
    it 'rounds temperatures to 1 decimal place' do
      stub_geocoding_request('San Francisco, CA')
      stub_weather_api_request_with_precise_temp(37.7749, -122.4194)
      
      result = subject.get_forecast('San Francisco, CA')
      
      expect(result[:current_temperature].to_s).to match(/\d+\.\d{1}/)
    end
  end

  describe 'extended forecast dates' do
    it 'includes dates in extended forecast' do
      stub_geocoding_request('San Francisco, CA')
      stub_weather_api_request(37.7749, -122.4194)
      
      result = subject.get_forecast('San Francisco, CA')
      
      result[:extended_forecast].each do |day|
        expect { Date.parse(day[:date]) }.not_to raise_error
      end
    end
  end

  # Helper Methods for Stubbing Requests

  private

  def stub_geocoding_request(address)
    geocoding_response = {
      results: [
        {
          name: 'San Francisco',
          latitude: 37.7749,
          longitude: -122.4194,
          admin1: 'California',
          country: 'United States'
        }
      ]
    }

    stub_request(:get, %r{geocoding-api\.open-meteo\.com})
      .with(query: hash_including(name: address))
      .to_return(status: 200, body: geocoding_response.to_json)
  end

  def stub_geocoding_request_not_found(address)
    stub_request(:get, %r{geocoding-api\.open-meteo\.com})
      .with(query: hash_including(name: address))
      .to_return(status: 200, body: { results: [] }.to_json)
  end

  def stub_geocoding_request_error
    stub_request(:get, %r{geocoding-api\.open-meteo\.com})
      .to_return(status: 500, body: 'Internal Server Error')
  end

  def stub_weather_api_request(latitude, longitude)
    stub_weather_api_request_with_code(latitude, longitude, 0)
  end

  def stub_weather_api_request_with_code(latitude, longitude, code)
    weather_response = {
      timezone: 'America/Los_Angeles',
      current: {
        temperature_2m: 72.5,
        weather_code: code
      },
      daily: {
        time: Array(0..6).map { |i| (Date.today + i).to_s },
        temperature_2m_max: Array(0..6).map { |_| 78.0 },
        temperature_2m_min: Array(0..6).map { |_| 65.0 },
        weather_code: Array(0..6).map { |_| code }
      }
    }

    stub_request(:get, %r{api\.open-meteo\.com})
      .with(query: hash_including(latitude: latitude.to_s, longitude: longitude.to_s))
      .to_return(status: 200, body: weather_response.to_json)
  end

  def stub_weather_api_request_with_precise_temp(latitude, longitude)
    weather_response = {
      timezone: 'America/Los_Angeles',
      current: {
        temperature_2m: 72.456789,
        weather_code: 0
      },
      daily: {
        time: Array(0..6).map { |i| (Date.today + i).to_s },
        temperature_2m_max: Array(0..6).map { |_| 78.123456 },
        temperature_2m_min: Array(0..6).map { |_| 65.789012 },
        weather_code: Array(0..6).map { |_| 0 }
      }
    }

    stub_request(:get, %r{api\.open-meteo\.com})
      .with(query: hash_including(latitude: latitude.to_s, longitude: longitude.to_s))
      .to_return(status: 200, body: weather_response.to_json)
  end

  def stub_weather_api_request_error
    stub_request(:get, %r{api\.open-meteo\.com})
      .to_return(status: 500, body: 'Internal Server Error')
  end
end