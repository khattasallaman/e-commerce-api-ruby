class OrderStatusUpdateJob < ApplicationJob
  queue_as :default

  def perform(order_id, old_status, new_status)
    order = Order.find(order_id)

    case new_status
    when 'shipped'
      OrderMailer.order_shipped(order).deliver_now
    else
    OrderMailer.order_status_update(order).deliver_now
    end

  rescue ActiveRecord::RecordNotFound
    Rails.logger.error "Order #{order_id} not found for status update email"
  end
end
