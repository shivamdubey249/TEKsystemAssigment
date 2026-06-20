class WeatherController < ApplicationController
  before_action :validate_address, only: [:forecast]

  def index
  end

  def forecast
    address = params[:address].strip

    begin
      result = WeatherForecast.fetch_cached_or_new(address)
      
      @forecast = result[:forecast]
      @from_cache = result[:from_cache]
      @cache_expires_in = @forecast.cache_expires_in if @from_cache

      render :forecast
    rescue WeatherForecastError => e
      handle_forecast_error(e)
    rescue StandardError => e
      handle_unexpected_error(e)
    end
  end

  private

  def validate_address
    if params[:address].blank?
      flash[:error] = "Please enter an address"
      redirect_to weather_index_path
    end
  end

  def handle_forecast_error(error)
    flash[:error] = "Unable to fetch forecast: #{error.message}"
    Rails.logger.warn("WeatherForecastError: #{error.message}")
    
    @address_attempted = params[:address]
    render :error
  end

  def handle_unexpected_error(error)
    flash[:error] = "An unexpected error occurred. Please try again."
    Rails.logger.error("Unexpected error in WeatherController: #{error.class} - #{error.message}\n#{error.backtrace}")
    
    @address_attempted = params[:address]
    render :error
  end
end