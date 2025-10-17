class Api::V1::PaymentsController < ApplicationController
  include Authenticatable

  before_action :set_order, only: [:create_payment, :confirm_payment]

  def create_payment
    unless @order.pending?
      return render json: { error: "Order is not in pending status"}, status: :unprocessable_entity
    end

    customer_result = get_or_create_customer
    return render json: { error: customer_result[:error]}, status: :unprocessable_entity unless customer_result[:success]

    payment_result = PaymentService.create_payment_intent(@order, params[:payment_method_id])

    if payment_result[:success]
      @order.update(payment_intent_id: payment_result[:payment_intent].id)

      render json: {
        client_secret: payment_result[:payment_intent].client_secret,
        payment_intent_id: payment_result[:payment_intent].id,
        order_id: @order.id
      }
    else
      render json: { error: payment_result[:error] }, status: :unprocessable_entity
    end
  end


  def confirm_payment
    payment_intent_id = params[:payment_intent_id]

    payment_result = PaymentService.confirm_payment_intent(payment_intent_id)

    if payment_result[:success]
      payment_intent = payment_result[:payment_intent]

      if payment_intent.status == 'succeeded'
        @order.update(
          status: 'processing',
          payment_status: 'paid',
          payment_intent_id: payment_intent.id
        )

        # Send confirmation email (we'll implement this later)
        OrderConfirmationJob.perform_later(@order)

        render json: {
          message: "Payment successful",
          order: @order.as_json(include: {
            order_items: {
              include: {
                product: { only: [:id, :name, :price]}
              }
            }
          })
        }
      else
        render json: {
          error: "Payment not completed",
          status: :unprocessable_entity
        }
      end
    else
      render json: {
        error: payment_result[:error],
        status: :unprocessable_entity
      }
    end
  end


  private

  def set_order
    @order = current_user.orders.find(params[:order_id])
  rescue ActiveRecord:RecordNotFound
    render json: {
      error: "Order not found",
      status: :not_found
    }
  end


  def get_or_create_customer
    if current_user.stripe_customer_id.present?
      begin
        customer = Stripe::Customer.retrieve(current_user.stripe_customer_id)
        return { success: true, customer: customer }
      rescue
        # If retrieval fails, create a new customer
      end
    end

    result = PaymentService.create_customer(current_user)

    if result[:success]
      current_user.update(stripe_customer_id: result[:customer].id)
    end

    result
  end
end