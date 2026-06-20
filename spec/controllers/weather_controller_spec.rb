# spec/controllers/weather_controller_spec.rb
#
# WeatherController Specifications
#
# Tests:
# - Index view rendering
# - Forecast retrieval and display
# - Error handling
# - Parameter validation

require 'rails_helper'

RSpec.describe WeatherController, type: :controller do
  describe 'GET #index' do
    it 'returns http success' do
      get :index
      expect(response).to have_http_status(:success)
    end

    it 'renders the index template' do
      get :index
      expect(response).to render_template(:index)
    end
  end

  describe 'POST #forecast' do
    context 'with valid address and fresh data' do
      it 'returns http success' do
        forecast = build(:weather_forecast)
        allow(WeatherForecast).to receive(:fetch_cached_or_new).and_return(
          { forecast: forecast, from_cache: false }
        )
        
        post :forecast, params: { address: 'San Francisco, CA' }
        
        expect(response).to have_http_status(:success)
      end

      it 'assigns forecast variable' do
        forecast = build(:weather_forecast)
        allow(WeatherForecast).to receive(:fetch_cached_or_new).and_return(
          { forecast: forecast, from_cache: false }
        )
        
        post :forecast, params: { address: 'San Francisco, CA' }
        
        expect(assigns(:forecast)).to eq(forecast)
      end

      it 'sets from_cache to false' do
        forecast = build(:weather_forecast)
        allow(WeatherForecast).to receive(:fetch_cached_or_new).and_return(
          { forecast: forecast, from_cache: false }
        )
        
        post :forecast, params: { address: 'San Francisco, CA' }
        
        expect(assigns(:from_cache)).to be false
      end

      it 'renders forecast template' do
        forecast = build(:weather_forecast)
        allow(WeatherForecast).to receive(:fetch_cached_or_new).and_return(
          { forecast: forecast, from_cache: false }
        )
        
        post :forecast, params: { address: 'San Francisco, CA' }
        
        expect(response).to render_template(:forecast)
      end
    end

    context 'with cached data' do
      it 'sets from_cache to true' do
        forecast = create(:weather_forecast, created_at: 15.minutes.ago)
        allow(WeatherForecast).to receive(:fetch_cached_or_new).and_return(
          { forecast: forecast, from_cache: true }
        )
        
        post :forecast, params: { address: 'San Francisco, CA' }
        
        expect(assigns(:from_cache)).to be true
      end

      it 'calculates cache expiration time' do
        forecast = create(:weather_forecast, created_at: 15.minutes.ago)
        allow(WeatherForecast).to receive(:fetch_cached_or_new).and_return(
          { forecast: forecast, from_cache: true }
        )
        
        post :forecast, params: { address: 'San Francisco, CA' }
        
        expect(assigns(:cache_expires_in)).to be > 0
      end
    end

    context 'with missing address' do
      it 'redirects to index' do
        post :forecast, params: { address: '' }
        
        expect(response).to redirect_to(weather_index_path)
      end

      it 'sets error flash message' do
        post :forecast, params: { address: '' }
        
        expect(flash[:error]).to be_present
      end
    end

    context 'with invalid address' do
      it 'renders error template' do
        allow(WeatherForecast).to receive(:fetch_cached_or_new)
          .and_raise(WeatherForecastError, 'Address not found')
        
        post :forecast, params: { address: 'InvalidAddress123' }
        
        expect(response).to render_template(:error)
      end

      it 'sets error flash message' do
        allow(WeatherForecast).to receive(:fetch_cached_or_new)
          .and_raise(WeatherForecastError, 'Address not found')
        
        post :forecast, params: { address: 'InvalidAddress123' }
        
        expect(flash[:error]).to include('Unable to fetch forecast')
      end

      it 'assigns attempted address' do
        allow(WeatherForecast).to receive(:fetch_cached_or_new)
          .and_raise(WeatherForecastError, 'Address not found')
        
        post :forecast, params: { address: 'InvalidAddress123' }
        
        expect(assigns(:address_attempted)).to eq('InvalidAddress123')
      end
    end

    context 'when API is unavailable' do
      it 'renders error template' do
        allow(WeatherForecast).to receive(:fetch_cached_or_new)
          .and_raise(WeatherForecastError, 'Weather service unavailable')
        
        post :forecast, params: { address: 'San Francisco, CA' }
        
        expect(response).to render_template(:error)
      end

      it 'logs the error' do
        allow(WeatherForecast).to receive(:fetch_cached_or_new)
          .and_raise(WeatherForecastError, 'Weather service unavailable')
        
        expect(Rails.logger).to receive(:warn).with(/WeatherForecastError/)
        
        post :forecast, params: { address: 'San Francisco, CA' }
      end
    end

    context 'with unexpected error' do
      it 'renders error template' do
        allow(WeatherForecast).to receive(:fetch_cached_or_new)
          .and_raise(StandardError, 'Unexpected error')
        
        post :forecast, params: { address: 'San Francisco, CA' }
        
        expect(response).to render_template(:error)
      end

      it 'logs the unexpected error' do
        allow(WeatherForecast).to receive(:fetch_cached_or_new)
          .and_raise(StandardError, 'Unexpected error')
        
        expect(Rails.logger).to receive(:error).with(/Unexpected error in WeatherController/)
        
        post :forecast, params: { address: 'San Francisco, CA' }
      end

      it 'displays generic error message to user' do
        allow(WeatherForecast).to receive(:fetch_cached_or_new)
          .and_raise(StandardError, 'Unexpected error')
        
        post :forecast, params: { address: 'San Francisco, CA' }
        
        expect(flash[:error]).to include('unexpected error')
      end
    end

    context 'with whitespace in address' do
      it 'strips whitespace before processing' do
        forecast = build(:weather_forecast)
        allow(WeatherForecast).to receive(:fetch_cached_or_new).and_return(
          { forecast: forecast, from_cache: false }
        )
        
        post :forecast, params: { address: '  San Francisco, CA  ' }
        
        expect(WeatherForecast).to have_received(:fetch_cached_or_new)
          .with('San Francisco, CA')
      end
    end
  end
end