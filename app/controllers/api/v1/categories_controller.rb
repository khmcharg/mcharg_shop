# categories_controller.rb
class Api::V1::CategoriesController < ApplicationController
  skip_before_action :authenticate_user!, only: [:index]
  def index
    categories = Category.all
    render json: categories, only: [:id, :name, :slug, :description]
  end
end