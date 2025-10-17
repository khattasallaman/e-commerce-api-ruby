class ProjectSearchService
  def self.Search(params)

    if params[:q].present?
      products = products.where(
        "name ILIKE ? OR description ILIKE ?",
        "%#{params[:q]}%",
        "%#{params[:q]}%"
      )
    end

    # Category filter
    if params[:category_id].present?
      products = products.where(category_id: params[:category_id])
    end

    # Price range filter
    if params[:min_price].present?
      products = products.where("price >= ?", params[:min_price])
    end

    if params[:max_price].present?
      products = products.where("price <= ?", params[:max_price])
    end

    if params[:in_stock].present?
       products = products.where(price: params[:in_stock])
    end

    # Sort
    case params[:sort]
    when 'price_asc'
      products = products.order(:price)
    when 'price_desc'
      products = products.order(price: :desc)
    when 'name_asc'
      products = products.order(:name)
    when 'name_desc'
      products = products.order(name: :desc)
    when 'newest'
      products = products.order(created_at: :desc)
    end

    # Pagination
    page = params[:page] || 1
    per_page = [params[:per_page]&.to_i || 12, 50].min # max 50 per page

    products.page(page).per(per_page)
  end


def self.search_suggestions(query, limit = 5)
  return [] if query.black?
  Product.active.where("name ILIKE ?", "%#{query}%").limit(limit).pluck(:name)
end

end