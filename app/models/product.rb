class Product < ApplicationRecord
    belongs_to :category
    has_many :order_items, dependent: :destroy
    has_many :cart_items, dependent: :destroy
    has_one_attached :image
    
    validates :name, presence: true
    validates :price, presence: true, numericality: { greater_than: 0 }
    validates :description, presence: true
    validates :stock_quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }
    
    scope :available, -> { where('stock_quantity > 0') }
    scope :by_category, ->(category_id) { where(category_id: category_id) }
    scope :search, ->(term) { where('name ILIKE ? OR description ILIKE ?', "%#{term}%", "%#{term}%") }
    
    def in_stock?
      stock_quantity > 0
    end
    
    def reduce_stock!(quantity)
      update!(stock_quantity: stock_quantity - quantity)
    end
  end