class CartItem < ApplicationRecord
  # 1. Allow the user to be nil for guest carts
  belongs_to :user, optional: true
  belongs_to :product
  
  validates :quantity, presence: true, numericality: { greater_than: 0 }
  
  # 2. Updated uniqueness validation
  # This ensures a user (or a guest) can't have duplicate rows for the same product
  validates :product_id, uniqueness: { 
    scope: [:user_id, :guest_token],
    message: "is already in the cart" 
  }
  
  def total_price
    product.price * quantity
  end
end