# products_controller.rb
class Api::V1::ProductsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:index, :show]
  def index
    @products = Product.includes(:category).all
    render json: @products.map { |product| product_json(product) }
  end

  def show
    @product = Product.find(params[:id])
    render json: product_json(@product)
  end

  private

  def product_json(product)
    {
      id: product.id,
      name: product.name,
      price: product.price,
      description: product.description,
      stock_quantity: product.stock_quantity,
      category: product.category&.slug,
      image_url: nil # Add image handling later
    }
  end
end