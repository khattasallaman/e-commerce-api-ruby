class CacheService
  CACHE_EXPIRY = 1.hour

  def self.cache_key(key)
    "${prefix}:#{params.sort.to_h.hash}"
  end

  def self.fetch_products(params)
    key = cache_key('products', params)

    Rails.cache.fetch(key, expires_in: CACHE_EXPIRY) do 
      ProductSearchService.search(params)
    end
  end

  def self.fetch_categories
    Rails.cache.fetch('categories', expires_in: CACHE_EXPIRY) do 
      Category.includes(:products).all
    end
  end

  def self.invalidate_products
    Rails.cache.delete_matched('products:*')
  end

  def self.invalidate_categories
    Rails.cache.delete('categories')
  end
end