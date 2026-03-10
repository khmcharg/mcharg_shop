# app/models/order.rb
class Order < ApplicationRecord
  belongs_to :user
  
  # Ensure the arguments (presence: true) are provided to the validates method
  validates :total_amount, presence: true
  validates :shipping_address, presence: true
  validates :status, presence: true
end