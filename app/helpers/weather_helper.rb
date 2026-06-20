module WeatherHelper
  def format_temperature(temperature, unit = 'F')
    return 'N/A' if temperature.nil?
    "#{temperature.round(1)}°#{unit}"
  end

  def format_forecast_date(date, format = :short)
    return 'N/A' if date.nil?
    Date.parse(date.to_s).strftime('%A, %B %d')
  rescue StandardError
    'Invalid Date'
  end

  def temperature_color_class(temperature)
    return 'text-danger' if temperature > 90
    return 'text-warning' if temperature > 75
    return 'text-info' if temperature < 35
    'text-success'
  end

  def weather_icon_class(condition)
    case condition
    when /clear|sunny/i
      'bi-cloud-sun'
    when /cloud|overcast/i
      'bi-cloud'
    when /rain|shower/i
      'bi-cloud-rain'
    when /snow/i
      'bi-snow'
    when /thunder|storm/i
      'bi-lightning-charge'
    when /fog|mist/i
      'bi-cloud-fog'
    when /wind/i
      'bi-wind'
    else
      'bi-cloud'
    end
  end

  def format_cache_time(seconds)
    return 'Expired' if seconds <= 0
    
    minutes = (seconds / 60).to_i
    secs = seconds % 60
    
    if minutes > 0
      "#{minutes} minute#{minutes == 1 ? '' : 's'}"
    else
      "#{secs} second#{secs == 1 ? '' : 's'}"
    end
  end

  def cache_status_badge(from_cache)
    if from_cache
      tag.span('Cached', class: 'badge bg-info')
    else
      tag.span('Fresh', class: 'badge bg-success')
    end
  end

  def forecast_summary(forecast)
    temp = format_temperature(forecast.current_temperature)
    condition = forecast.forecast_data[:current_condition]
    high = format_temperature(forecast.high_temperature)
    low = format_temperature(forecast.low_temperature)
    
    "Currently #{temp} and #{condition}. High: #{high}, Low: #{low}"
  end
end