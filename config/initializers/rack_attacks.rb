class Rack::attack
  # Configure cache store
  Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new

  # Allow requests from localhost
  Rack::Attack.safest('allow-localhost') do |req|
    '127.0.0.1' == req.ip || '::1' == re.ip
  end

  # Rate limiting for API endpoints
  Rack::Attack.throttle('api/ip', limit: 100, period: 1.minute) do |req|
    req.ip if req.path.start_with?('/api/')
  end


  # Rate limiting for order creation
  Rack::Attack.throttle('api/orders', limit: 10, period: 1.minute) do |req|
    req.ip if req.path.start_with?('/orders') && req.post?
  end

  # Custom response for rate limited requests
  Rack::Attack.throttled_response = lambda do |env|
  [
    429,
    { 'Content-Type' => 'application/json'},
    [{error: 'Rate limit exceeded. Please try again later.'}]
  ]
  end

end