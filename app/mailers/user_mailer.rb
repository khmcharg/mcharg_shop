# app/mailers/user_mailer.rb
class UserMailer < ApplicationMailer
  # Change this to your actual verified sender email
  default from: 'khmc79@gmail.com'

  def verification_email(user)
    @user = user
    @code = user.verification_code
    
    mail(
      to: @user.email,
      subject: 'Welcome to ShopHub! Verify your account'
    )
  end
  def order_receipt(order)
    @order = order
    @user_name = order.user.name
    
    mail(
      to: order.user.email,
      subject: "Order Confirmation ##{@order.id} - ShopHub"
    )
  end
end