class PaymentService
  def self.create_payment_intent(order, payment_method_id)
    begin
      payment_intent = Stripe::PaymentIntent.create({
        amount: (order.total_amount * 100).to_i,
        currency: 'usd',
        payment_method: payment_method_id,
        confirmation_method: 'manual',
        confirm: true,
        metadata: {
          order_id: order.id,
          user_id: order.user_id
        }
      })

      {
        success: true,
        payment_intent: payment_intent
      }
    rescue Stripe::CardError => e
      {
        success: false,
        error: e.message
      }
    rescue Stripe::InvalidRequestError => e
      {
        success: false,
        error: "Invalid payment request: #{e.message}"
      }
    rescue => e
      {
        success: false,
        error: "Payment processing failed: #{e.message}"
      }
    end
  end

  self.confirm_payment_intent(payment_intent_id)
  begin
    payment_intent = Stripe::PaymentIntent.retrieve(payment_intent_id)
    payment_intent.confirm

    {
      success: true,
      payment_intent: payment_intent
    }

  rescue Stripe::CardError => e
    {
      success: false,
      error: e.message
    }
  rescue => e
    {
      success: false,
      error: "Payment confirmation failed: #{e.message}"
    }
  end


  def self.create_customer(user)
    begin
      customer = Stripe::Customer.create({
        email: user.email,
        name: user.name,
        metadata: {
          user_id: user.id
        }
      })

      {
        success: true,
        customer: customer
      }
    rescue => e
      {
        success: false,
        error: "Customer creation failed #{e.message}"
      }
    end
  end
  
end