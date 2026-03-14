# app/controllers/api/v1/orders_controller.rb
class Api::V1::OrdersController < ApplicationController
  # Allow guests to place orders
  skip_before_action :authenticate_user!, only: [:create]

  def create
    # Require a logged-in user for checkout by default.
    if current_user
      order_user = current_user
    elsif params.dig(:order, :email).present?
      order_user = User.find_or_create_by!(email: params[:order][:email]) do |u|
        u.password = SecureRandom.hex(10)
        u.name = "Guest Customer"
        u.verified = true
      end
    else
      render json: { error: "Checkout requires login or email" }, status: :unauthorized
      return
    end

    @order = order_user.orders.build(order_params)
    @order.status = "confirmed"

    if @order.save
      UserMailer.order_receipt(@order).deliver_now
      # Clear the correct cart
      if current_user
        current_user.cart_items.destroy_all
      else
        CartItem.where(guest_token: params[:order][:guest_token]).destroy_all
      end
      
      render json: { 
        id: @order.id, 
        message: "Order placed successfully!",
        total: @order.total_amount 
      }, status: :created
    else
      render json: { errors: @order.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def order_params
    params.require(:order).permit(:shipping_address, :payment_method, :total_amount)
  end
end