class Api::V1::Admin::OrdersController < ApplicationController
  include Authenticatable

  before_action :ensure_admin

  before_action :set_order, only: [:show, :update_status]

  def index
    @orders = Order.includes(:user, :order_items, :products).order(created_at: :desc).page(params[:page]).per(params[:per_page] || 10)


    @orders = @orders.where(status: params[:status]) if params[:status].present?

    render json: {
      orders: @orders.as_json(include: {
        user: { only: [:id, :name, :email]},
        order_items: {
          include: {
            product: { only: [:id, :name, :price] }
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
      user: { only: [:id, :name, :email, :phone, :address]},
      order_items: {
        include: {
          product: { only: [:id, :name, :price, :images]}
        }
      }
    })
  end


  def update_status
    old_status = @order.status
    new_status = params[:status]

    if @order.update(status: new_status)
      OrderStatusUpdateJob.perform_later(@order.id, old_status, new_status)

      render json: {
        message: "Order status updated to #{new_status}"
      }
    else
      render json: {
        error: @order.errors
      }, status: :unprocessable_entity
    end
  end



  private
  def set_order
    @order = Order.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Access denied. Admin privileges required"}, status: :not_found
  end

  def ensure_admin
    unless current_user&.admin?
      render json: { error: "Access denied. Admin privileges required"}, status: :forbidden
    end
  end
end