class Api::V1::CartsController < ApplicationController
  include Authenticatable

  before_action :set_cart

  def show
    render json: {
      cart: @cart.as_json(include: {
        cart_items: {
          include: {
            product: { only: [:id, :name, :price, :images]}
          }
        }
      }),
      total_items: @cart.total_items,
      total_price: @cart.total_price
    }
  end


  def add_item
    product = Product.find(params[:product_id])
    quantity = params[:quantity] || 1

    if product.in_stock?
      @cart.add_product(product, quantity)
      render json: { message: "Product added to cart"}
    else
      render json: { error: "Product is out of stock"}, status: :unprocessable_entity
    end

  rescue ActiveRecord::RecordNotFound
    render json: { error: "Product not found"}, status: :not_found
  end


  def update_item
    product = Product.find(params[:product_id])
    quantity = params[:quantity] || 1
    @cart.update_quantity(product, quantity)
    render json: { message: "Cart updated"}

  rescue ActiveRecord::RecordNotFound
    render json: { error: "Product not found"}, status: :not_found
  end

  def remove_item
    product = Product.find(params[:product_id])
    @cart.remove_product(product)

    render json: { message: "Product removed from cart"}
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Product not found"}, status: :not_found
  end


  def clear
    @cart.clear
    render json: { message: "Cart cleared"}
  end

  private
  def set_cart
    @cart = current_user.cart
  end
end