class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound do |e|
    render json: {
      error: e.message
    }, status: :not_found
  end

  rescue_from ArgumentError do |e|
    render json: {
        error: e.message
      }, status: :unprocessable_entity
  end

  rescue_from ActiveRecord::RecordInvalid do |e|
    render json: {
      error: e.message
    }, status: :unprocessable_entity
  end

  rescue_from ActionDispatch::Http::Parameters::ParseError do |e|
    render json: {
      error: e.message
    }, status: :bad_request
  end

  rescue_from ValidationError do |e|
    render json: {
      error: e.message
    }, status: :unprocessable_entity
  end
end
