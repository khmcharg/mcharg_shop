class ApplicationController < ActionController::Base
  # Protect all routes by default
  before_action :authenticate_user!

  def current_user
    @current_user
  end

  private

  def authenticate_user!
    header = request.headers['Authorization']
    token = header.split(' ').last if header
    
    if token
      begin
        # Decode the JWT token sent from your React app
        decoded = JWT.decode(token, Rails.application.credentials.secret_key_base, true, { algorithm: 'HS256' })
        @current_user = User.find(decoded[0]['user_id'])
      rescue JWT::DecodeError, ActiveRecord::RecordNotFound
        # If the token is bad, we don't set current_user
      end
    end
  end
end