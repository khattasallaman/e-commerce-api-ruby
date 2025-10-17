class Api::V1::OrderController < ApplicationController
  include Authenticatable

  before_action :set_order, only: [:show, :update, :destroy]

  def index
    @order = current_user.includes(:order_items, :products).order(created_at: :desc).page(params[:page]).per(params[:per_page] || 10)


    render json: {
      orders: @orders.as_json(include: {
        order_items: {
          include: {
            product: {only: [:id, :name, :price]}
          }
        }
      }),
      pagination: {
        current_page: @orders.current_page,
        total_pages: @orders.total_pages,
        total_count: @orders.total_count
      }
    }
  end


  def show
    render json: @order.as_json(include: {
      order_items: {
        include: {
          product: { only: [:id, :name, :price, :images]}
        }
      }
    })
  end

  def Create
    @order = current_user.orders.build(order_params)
    @order.status = 'pending'

    if transfer_cart_to_order
      @order.update_total!

      current_user.cart.clear

      OrderConfirmationJob.perform_later(@order.id)

      render json: {
        order: @order.as_json(
          include:{
            product: {only: [:id, :name, :price]}
          }
        ),
        message: "Order created successfully"
      }, status: :created
    else
      render json: {
        error: "Failed to create order"
      }, status: :unprocessable_entity
    end
  end


  def update
    if @order.update(order_params)
      render json: @order
    else
      render json: {
        error: @order.errors
      }, status: :unprocessable_entity
    end
  end


  def cancel
    if @order.pending?
      @order.update(status: 'cancelled')

      restore_stock_quantities
      render json: {
        error: "Order cancelled successfully"
      }
    else
      render json: {
        error: "Only pending orders can be cancelled"
      }, status: :unprocessable_entity
    end
  end


  private


  def set_order
    @order = current_user.orders.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      error: "Order not found"
    }, status: :not_found
  end

  def order_params
    params.require(:order).permit(:shipping_address)
  end

  def transfer_cart_to_order
    cart = current_user.cart

    return false if cart.empty?
    
    cart.cart_items.each do |cart_item|
      if cart_item.product.stock_quantity < cart_item.quantity
        @order.errors.add(:base, "Insufficient stock for #{cart_item.product.name}") 
        return false
      end

      # Create order items
      @order.order_item.create!(
        product: cart_item.product,
        quantity: cart_item.quantity,
        unit_price: cart_item.product.price
      )


      cart_items.product.update!(stock_quantity: cart_item.product.stock_quantity - cart_item.quantity)
    end
    true
  end


  def restore_stock_quantities
    @order.order_items.each do |order_item|
      order_item.product.update!(
        stock_quantity: order_item.product.stock_quantity + order_item.quantity
      )
    end
  end
end