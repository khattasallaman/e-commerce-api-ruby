class Api::V1::ProductsController < ApplicationController


  include Authenticatable
  before_action :set_product, only: [:show, :update, :destroy]

  def index
    @products = ProductSearchService.Search(params)

    render json: {
      products: @products.as_json(include: :category),
      pagination: {
        current_page: @products.current_page,
        total_pages: @products.total_pages,
        total_count: @products.total_count,
        per_page: @products.per_page
      },
      filters: {
        categories: Category.all.as_json(only: [:id, :name]),
        price_page: {
          min: Product.minimum(:price),
          max: Product.maximum(:price)
        }
      }
    }
  end

  def search_suggestions
    @suggestions = ProductSearchService.search_suggestions(params[:q])
    render json: { suggestions: @suggestions }
  end

  def show 
   render json: @product.as_json(include: :category)
  end


  def create
    @product = Product.new(product_params)

    if @product.save
      render json: @product.as_json(include: :category), status: :created
    else
      render json: { error: @product.errors }, status: :unprocessable_entity
    end
  end

  def update
    if @product.update(product_params)
      render json: @product.as_json(include: :category)
    else
      render json: { error: @product.errors }, status: :unprocessable_entity
    end
  end

  def destroy
    @product.destroy
    render json: { message: "Product deleted successfully"}
  end

  def set_product
    @product = Product.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Product not found" }, status: :not_found
  end

  def product_params
    params.require(:product).permit(:name, :description, :price, :stock_quantity, :category_id, :active, images: [])
  end

end