class User < ApplicationRecord
  has_secure_password
  has_many :orders, dependent: :destroy
  has_one :cart, dependent: :destroy


  validates :name, presence: true, length: { minimum: 3, maximum: 50 }
  validates :email, presence: true, uniqueness: true, format: { with: /\A[\w+\-.]+@[a-z\d\-]+(\.[a-z\d\-]+)*\.[a-z]+\z/i }
  validates :password, presence: true, length: { minimum: 6 }, on: :create
  validates :role, presence: true, inclusion: { in: %w[customer admin]}
  validates :phone, presence: true, format: { with: /\A\d{10,15}\z/ }
  validates :stripe_customer_id, presence: true, uniqueness: true, allow_nil: true


  scope :customers, -> { where(role: "customer")}
  scope :admins, -> { where(role: "admin")}


  def admin?
    role == "admin"
  end

  def customer?
    role == "customer"
  end


  after_create :create_cart

  private
  def create_cart
    create_cart!
  end
end
