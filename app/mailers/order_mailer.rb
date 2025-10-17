class OrderMailer < ApplicationMailer
  default from: 'noreply@khattaecommerce.com'

  def order_confirmation(order)
  @order = order
  @user = order.user
  @order_items = order.order_items.includes(:product)

  mail(
    to: @user.email,
    subject: "Order Confirmation - Order ##{@order.id}"
  )
  end


  def payment_confirmation(order)
  @order = order
  @user = order.user
  @order_items = order.order_items.includes(:product)

  mail(
    to: @user.email,
    subject: "Payment Confirmed - Order ##{@order.id}"
  )
  end


  def order_status_update(order)
  @order = order
  @user = order.user
  @order_items = order.order_items.includes(:product)


  mail(
    to: @user.email,
    subject: "Order Status Update - Order ##{@order.id}"
  )
  end
end