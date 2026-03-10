# app/controllers/api/v1/auth_controller.rb
class Api::V1::AuthController < ApplicationController
  skip_before_action :authenticate_user!, only: [:login, :register, :verify]
  
  def login
    # Handle both nested and flat parameter formats
    email = params[:email] || params.dig(:user, :email)
    password = params[:password] || params.dig(:user, :password)
    
    if email.blank? || password.blank?
      render json: { error: 'Email and password are required' }, status: :bad_request
      return
    end
    
    user = User.find_by(email: email)
    
    if user && user.authenticate(password)
      token = generate_token(user)
      render json: {
        message: 'Login successful',
        token: token,
        user: {
          id: user.id,
          email: user.email,
          name: user.name,
          role: user.role
        }
      }
    else
      render json: { error: 'Invalid email or password' }, status: :unauthorized
    end
  end
  
  # app/controllers/api/v1/auth_controller.rb
  def register
    user = User.new(user_params_nested)
    # Generate a 6-digit code
    user.verification_code = rand(100000..999999).to_s
    user.verification_sent_at = Time.current
    user.verified = false

    if user.save
      # Send the email (You'll need to set up a Mailer)
      UserMailer.verification_email(user).deliver_now
      render json: { message: 'Verification code sent to your email' }, status: :created
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # app/controllers/api/v1/auth_controller.rb
  def verify
    # Use params[:email] which you should be sending from React
    user = User.find_by(email: params[:email])
    
    if user && user.verification_code == params[:code]
      user.update(verified: true, verification_code: nil)
      
      # Generate a token so the user is logged in immediately after verifying
      token = generate_token(user) 
      
      render json: {
        message: 'Verification successful',
        token: token,
        user: {
          id: user.id,
          email: user.email,
          name: user.name
        }
      }
    else
      render json: { error: 'Invalid verification code' }, status: :unauthorized
    end
  end
  
  def me
    render json: {
      user: {
        id: current_user.id,
        email: current_user.email,
        name: current_user.name,
        role: current_user.role
      }
    }
  end
  
  private
  
  def user_params_nested
    params.require(:user).permit(:email, :name, :password, :password_confirmation)
  end
  
  def user_params_flat
    params.permit(:email, :name, :password, :password_confirmation)
  end
  
  def user_params
    user_params_nested
  end
  
  def generate_token(user)
    JWT.encode(
      {
        user_id: user.id,
        exp: 24.hours.from_now.to_i
      },
      Rails.application.credentials.secret_key_base,
      'HS256'
    )
  end
end