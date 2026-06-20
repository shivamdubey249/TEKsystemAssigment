class WeatherForecast < ApplicationRecord
  validates :zip_code, presence: true, format: { with: /\A\d{5}\z/, message: "must be a valid 5-digit zip code" }
  validates :current_temperature, presence: true, numericality: true
  validates :forecast_data, presence: true
  validates :retrieved_at, presence: true

  # Scopes for efficient querying
  scope :by_zip_code, ->(zip_code) { where(zip_code: zip_code) }
  scope :not_expired, -> { where("created_at > ?", 30.minutes.ago) }
  scope :expired, -> { where("created_at <= ?", 30.minutes.ago) }

  CACHE_DURATION = 30.minutes
  TEMPERATURE_PRECISION = 2

  before_save :normalize_zip_code

  def self.fetch_cached_or_new(zip_code)
    cached_forecast = find_cached(zip_code)
    return { forecast: cached_forecast, from_cache: true } if cached_forecast.present?

    fetch_fresh_forecast(zip_code)
  end

  def self.find_cached(zip_code)
    by_zip_code(zip_code).not_expired.order(created_at: :desc).first
  end

  def self.fetch_fresh_forecast(zip_code)
    service = WeatherService.new
    forecast_data = service.get_forecast(zip_code)

    cached_forecast = create!(
      zip_code: zip_code,
      current_temperature: forecast_data[:current_temperature],
      high_temperature: forecast_data[:high_temperature],
      low_temperature: forecast_data[:low_temperature],
      forecast_data: forecast_data,
      retrieved_at: Time.current
    )

    { forecast: cached_forecast, from_cache: false }
  rescue WeatherService::WeatherServiceError => e
    raise WeatherForecastError, "Failed to fetch forecast: #{e.message}"
  end

  def self.cleanup_expired_cache
    expired.delete_all
  end

  def cached?
    (Time.current - created_at) < CACHE_DURATION
  end

  def cache_expires_in
    remaining = (CACHE_DURATION - (Time.current - created_at)).to_i
    [remaining, 0].max
  end

  private


  def normalize_zip_code
    self.zip_code = zip_code.to_s.strip.upcase if zip_code.present?
  end
end

class WeatherForecastError < StandardError; end