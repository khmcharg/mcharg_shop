class User < ApplicationRecord
  has_secure_password # Enables .authenticate(password) used in AuthController
  
  validates :email, presence: true, uniqueness: true
  has_many :cart_items
  has_many :orders

  def generate_verification_code
    self.verification_code = sprintf('%06d', rand(10**6))
    save
  end
end