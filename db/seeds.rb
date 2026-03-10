electronics = Category.create!(name: 'Electronics', description: 'Electronic devices and gadgets')
home = Category.create!(name: 'Home & Garden', description: 'Home and garden products')
fashion = Category.create!(name: 'Fashion', description: 'Clothing and accessories')

# Create products
Product.create!([
  {
    name: 'Wireless Headphones',
    description: 'High-quality wireless headphones with noise cancellation',
    price: 99.99,
    stock_quantity: 50,
    category: electronics
  },
  {
    name: 'Coffee Mug',
    description: 'Ceramic coffee mug perfect for your morning brew',
    price: 14.99,
    stock_quantity: 100,
    category: home
  },
  {
    name: 'Running Shoes',
    description: 'Comfortable running shoes for all terrains',
    price: 129.99,
    stock_quantity: 30,
    category: fashion
  },
  {
    name: 'Smartphone',
    description: 'Latest smartphone with advanced features',
    price: 699.99,
    stock_quantity: 25,
    category: electronics
  },
  {
    name: 'Desk Lamp',
    description: 'Modern LED desk lamp with adjustable brightness',
    price: 39.99,
    stock_quantity: 75,
    category: home
  },
  {
    name: 'Leather Jacket',
    description: 'Premium leather jacket for style and comfort',
    price: 199.99,
    stock_quantity: 20,
    category: fashion
  }
])