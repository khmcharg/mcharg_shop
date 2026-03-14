# app/controllers/api/v1/cart_items_controller.rb
class Api::V1::CartItemsController < ApplicationController
  # Allow guests to interact with the cart
  skip_before_action :authenticate_user!, only: [:index, :create, :update, :destroy]

  def index
    @cart_items = current_cart_scope.includes(:product)
    render json: @cart_items.map { |item| cart_item_json(item) }
  end

  def create
    @cart_item = current_cart_scope.find_or_initialize_by(product_id: cart_item_params[:product_id])

    # Ensure guest_token is always present for guest cart items
    if current_user.nil?
      guest_token = params[:guest_token].presence || SecureRandom.uuid
      params[:guest_token] = guest_token
      @cart_item.guest_token = guest_token
    end

    # Logic to update quantity
    if @cart_item.persisted?
      @cart_item.quantity += cart_item_params[:quantity].to_i
    else
      @cart_item.quantity = cart_item_params[:quantity]
      @cart_item.guest_token ||= params[:guest_token] if current_user.nil?
    end
    
    if @cart_item.save
      render json: cart_item_json(@cart_item), status: :created
    else
      # This prevents the 204 No Content error by returning the actual validation errors
      render json: { errors: @cart_item.errors.full_messages }, status: :unprocessable_entity
    end
  end
  
  def update
    # Use current_cart_scope instead of current_user.cart_items
    @cart_item = current_cart_scope.find(params[:id])
    
    if @cart_item.update(cart_item_params)
      render json: cart_item_json(@cart_item)
    else
      render json: { errors: @cart_item.errors.full_messages }, status: :unprocessable_entity
    end
  end
  
  def destroy
    # Use current_cart_scope instead of current_user.cart_items
    @cart_item = current_cart_scope.find(params[:id])
    @cart_item.destroy
    head :no_content
  end
  
  private
  
  def cart_item_params
    params.require(:cart_item).permit(:product_id, :quantity)
  end
  
  def cart_item_json(cart_item)
    {
      id: cart_item.id,
      product: {
        id: cart_item.product.id,
        name: cart_item.product.name,
        price: cart_item.product.price
      },
      quantity: cart_item.quantity
    }
  end

  private

  def current_cart_scope
    if current_user
      current_user.cart_items
    elsif params[:guest_token].present?
      CartItem.where(guest_token: params[:guest_token])
    else
      # If no user and no guest token, return nothing to prevent accessing other guests' carts
      CartItem.none
    end
  end
end