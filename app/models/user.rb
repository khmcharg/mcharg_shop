# app/models/user.rb
class User < ApplicationRecord
  has_secure_password
  has_many :cart_items, dependent: :destroy
  has_many :orders, dependent: :destroy
  
  validates :email, presence: true, uniqueness: true
  validates :name, presence: true
  validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }
  
  # Set default role if not provided
  after_initialize :set_default_role, if: :new_record?
  
  private
  
  def set_default_role
    self.role ||= 'customer'
  end
end