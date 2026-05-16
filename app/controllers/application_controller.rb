class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound do |e|
    render json: {
      error: e.message
    }, status: :not_found
  end

  rescue_from Tasks::Update::InvalidOccurrenceDateError do |e|
    render json: {
      error: e.message
    }, status: :unprocessable_entity
  end

  rescue_from ArgumentError do |e|
    render json: {
        error: e.message
      }, status: :unprocessable_entity
  end
end
