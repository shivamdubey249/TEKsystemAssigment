class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception

  rescue_from StandardError, with: :handle_server_error
  rescue_from ActionController::ParameterMissing, with: :handle_missing_parameter

  before_action :set_response_headers

  protected

  def set_response_headers
    response.headers['X-Frame-Options'] = 'SAMEORIGIN'
    
    response.headers['X-Content-Type-Options'] = 'nosniff'
    
    response.headers['X-XSS-Protection'] = '1; mode=block'
    
    response.headers['Cache-Control'] = 'no-cache, no-store, must-revalidate'
    response.headers['Pragma'] = 'no-cache'
    response.headers['Expires'] = '0'
  end

  def handle_missing_parameter(exception)
    Rails.logger.warn("Missing parameter: #{exception.message}")
    render json: { error: exception.message }, status: :bad_request
  end

  def handle_server_error(exception)
    Rails.logger.error("Server error: #{exception.class} - #{exception.message}\n#{exception.backtrace}")
    render json: { error: 'An unexpected error occurred' }, status: :internal_server_error
  end
end