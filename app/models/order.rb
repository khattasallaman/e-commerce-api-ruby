class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  validates :status, presence: true, inclusion: { in: %w[pending processing shipped delivered cancelled]}
  validates :payment_status, inclusion: {
    in: "%w[pending paid failed refunded]%", allow_nil: true
  }
  validates :total_amount, presence: true, numericality: { greater_than: 0 }
  validates :shipping_address, presence: true, length: { minimum: 10 }

  scope :pending, -> { where(status: "pending")}
  scope :processing, -> { where(status: "processing")}
  scope :shipped, -> { where(status: "shipped")}
  scope :delivered, -> { where(status: "delivered")}
  scope :cancelled, -> { where(status: "cancelled")}
  scope :paid, -> { where(payment_status: 'paid')}


  def calculate_total
    order_items.sum { |item| item.quantity * item.unit_price  }
  end

  def update_total!
    update(total_amount: calculate_total)
  end

  def pending?
    status == "pending"
  end

  def paid?
    payment_status == "paid"
  end

  def can_be_cancelled?
  pending? && !paid?
  end
end
