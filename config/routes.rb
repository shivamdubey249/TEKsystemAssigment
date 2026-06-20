# config/routes.rb
#
# Weather Forecast Application Routes
#
# RESTful routing for weather forecast application
# GET  /weather           - Display forecast search form
# POST /weather/forecast  - Request and display forecast

Rails.application.routes.draw do
  # Weather Forecast Routes
  scope path: '/weather', controller: :weather do
    # GET /weather - Display search form
    get '/', action: :index, as: :weather_index
    
    # POST /weather/forecast - Process forecast request
    post '/forecast', action: :forecast, as: :weather_forecast
    
    # GET /weather/forecast - Allow GET method as well (for shareable links)
    get '/forecast', action: :forecast
  end

  # Root route (optional)
  root 'weather#index'

  # Health check endpoint (useful for monitoring/load balancers)
  get 'health', to: proc { |env| [200, {}, ['OK']] }
end