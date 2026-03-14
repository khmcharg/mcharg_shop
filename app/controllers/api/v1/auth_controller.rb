class Api::V1::AuthController < ApplicationController
  skip_before_action :authenticate_user!, only: [:request_code, :login_with_code, :register]

  def request_code
    user = User.find_by(email: params[:email])
    if user
      # Generate a random 6-digit code
      user.update(verification_code: sprintf('%06d', rand(10**6)))
      
      # Use the mailer you uploaded
      UserMailer.verification_email(user).deliver_now
      
      render json: { message: "Code sent!" }
    else
      render json: { error: "User not found" }, status: :not_found
    end
  end

  def register
    user = User.new(register_params)
    if user.save
      code = sprintf('%06d', rand(10**6))
      user.update(verification_code: code, verification_sent_at: Time.current)

      begin
        UserMailer.verification_email(user).deliver_now
        render json: { message: 'User created. Verification code sent to your email.' }, status: :created
      rescue StandardError => e
        Rails.logger.error("Failed to send verification email: #{e.class} #{e.message}")
        render json: {
          message: 'User created. Verification code generated but email delivery failed.',
          warning: 'Please configure SMTP credentials or check development mail settings.'
        }, status: :created
      end

    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def login_with_code
    user = User.find_by(email: params[:email], verification_code: params[:code])
    if user
      # Create your JWT token here
      token = JWT.encode({ user_id: user.id }, Rails.application.credentials.secret_key_base)
      render json: { token: token, user: user }
    else
      render json: { error: "Invalid code" }, status: :unauthorized
    end
  end

  private

  def register_params
    params.require(:user).permit(:email, :password, :password_confirmation, :name)
  end
end