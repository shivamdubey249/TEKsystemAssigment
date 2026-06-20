require 'net/http'
require 'json'

class WeatherService
  # Constants
  OPEN_METEO_API_BASE = "https://api.open-meteo.com/v1"
  GEOCODING_API_BASE = "https://geocoding-api.open-meteo.com/v1"
  REQUEST_TIMEOUT = 10 # seconds
  MAX_RETRIES = 3
  RETRY_DELAY = 1 # second

  # Custom Exceptions
  class WeatherServiceError < StandardError; end
  class GeocodeError < WeatherServiceError; end
  class APIError < WeatherServiceError; end
  class TimeoutError < WeatherServiceError; end

  def initialize
    @retry_count = 0
  end

  def get_forecast(address)
    coordinates = geocode_address(address)
    fetch_weather_data(coordinates)
  end

  private

  def geocode_address(address)
    response = make_request(
      "#{GEOCODING_API_BASE}/search",
      { name: address, count: 1, language: "en", format: "json" }
    )

    results = response['results']
    raise GeocodeError, "Address not found: #{address}" if results.nil? || results.empty?

    result = results.first
    {
      latitude: result['latitude'],
      longitude: result['longitude'],
      name: result['name'],
      admin1: result['admin1'],
      country: result['country']
    }
  rescue JSON::ParserError => e
    raise APIError, "Invalid response from geocoding service: #{e.message}"
  end

  def fetch_weather_data(coordinates)
    params = {
      latitude: coordinates[:latitude],
      longitude: coordinates[:longitude],
      current: "temperature_2m,weather_code",
      daily: "temperature_2m_max,temperature_2m_min,weather_code",
      temperature_unit: "fahrenheit",
      timezone: "auto"
    }

    response = make_request("#{OPEN_METEO_API_BASE}/forecast", params)
    transform_forecast_response(response, coordinates)
  rescue JSON::ParserError => e
    raise APIError, "Invalid response from weather service: #{e.message}"
  end

  def make_request(url, params = {})
    uri = URI(url)
    uri.query = URI.encode_www_form(params)

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == 'https'
    http.read_timeout = REQUEST_TIMEOUT

    request = Net::HTTP::Get.new(uri)
    
    begin
      response = http.request(request)
      handle_response(response)
    rescue Net::OpenTimeout, Net::ReadTimeout => e
      retry_request(url, params, "Request timeout: #{e.message}")
    rescue StandardError => e
      raise APIError, "Network error: #{e.message}"
    end
  end

  def handle_response(response)
    unless response.code.to_i == 200
      raise APIError, "API returned status #{response.code}: #{response.body}"
    end

    JSON.parse(response.body)
  end

  def retry_request(url, params, error_message)
    @retry_count += 1
    
    if @retry_count >= MAX_RETRIES
      raise TimeoutError, "Request failed after #{MAX_RETRIES} retries: #{error_message}"
    end

    sleep(RETRY_DELAY)
    make_request(url, params)
  end

  def transform_forecast_response(response, coordinates)
    current = response['current'] || {}
    daily = response['daily'] || {}

    {
      location: coordinates[:name],
      state: coordinates[:admin1],
      country: coordinates[:country],
      latitude: coordinates[:latitude],
      longitude: coordinates[:longitude],
      
      # Current conditions
      current_temperature: current['temperature_2m'].to_f.round(1),
      current_condition: weather_code_to_description(current['weather_code']),
      
      # Today's forecast
      high_temperature: daily['temperature_2m_max']&.first.to_f.round(1),
      low_temperature: daily['temperature_2m_min']&.first.to_f.round(1),
      
      # Extended forecast (7 days)
      extended_forecast: build_extended_forecast(daily),
      
      # Metadata
      retrieved_at: Time.current,
      timezone: response['timezone']
    }
  end

  def build_extended_forecast(daily)
    return [] unless daily['time'] && daily['temperature_2m_max']

    daily['time'].map.with_index do |date, index|
      {
        date: date,
        high: daily['temperature_2m_max'][index].to_f.round(1),
        low: daily['temperature_2m_min'][index].to_f.round(1),
        condition: weather_code_to_description(daily['weather_code'][index])
      }
    end
  end

  def weather_code_to_description(code)
    return "Unknown" if code.nil?

    case code
    when 0 then "Clear sky"
    when 1, 2 then "Mostly clear"
    when 3 then "Overcast"
    when 45, 48 then "Foggy"
    when 51, 53, 55 then "Light rain"
    when 61, 63 then "Rainy"
    when 65 then "Heavy rain"
    when 71, 73, 75 then "Snowy"
    when 77 then "Snow grains"
    when 80, 81 then "Rain showers"
    when 82 then "Heavy rain showers"
    when 85, 86 then "Snow showers"
    when 95, 96, 99 then "Thunderstorm"
    else "Unknown"
    end
  end
end