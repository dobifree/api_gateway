# config/initializers/rack_attack.rb
Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new

Rack::Attack.throttle("api/v1/gateway", limit: 10, period: 60) do |request|
  request.path.start_with?("/api/v1/gateway") && request.ip
end

Rack::Attack.throttled_responder = lambda do |env|
  body = { error: "Too Many Requests", retry_after: "60 seconds" }.to_json
  [429, { "Content-Type" => "application/json" }, [body]]
end

# Deshabilitar en test
Rack::Attack.enabled = !Rails.env.test?