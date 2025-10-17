class PaymentConfirmationJob < ApplicationJob
  queue_as :default

  def perform(order_id)
    order = Order.find(order_id)
    OrderMailer.payment_confirmation(order).deliver_now

  rescue ActiveRecord::RecordNotFound
    Rails.logger.error "Order #{order_id} not found for payment confirmation email"
  end
end