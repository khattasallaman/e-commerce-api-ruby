class Product < ApplicationRecord
  belongs_to :category
  has_many :order_items, dependent: :destroy
  has_many :orders, through: :order_items

  has_many :cart_items, dependent: :destroy
  has_many :carts, through: :cart_items

  has_many_attached :images

  validates :name, presence: true, length: { minimum: 3, maximum: 100 }
  validates :description, presence: true, length: { minimum: 10 }
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :stock_quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :active, inclusion: { in: [true, false] }


  scope :active, -> { where(active: true) }
  scope :in_stock, -> { where("stock_quantity > 0")}
  scope :by_category, ->(category_id) { where(category_id: category_id)}


  def in_stock?
    stock_quantity > 0
  end

  def out_of_stock?
    stock_quantity == 0
  end


  def in_cart?
    cart_items.exists?
  end

  def total_in_carts
    cart_items.sum(:quantity)
  end
end
