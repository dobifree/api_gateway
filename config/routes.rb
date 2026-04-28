# config/routes.rb
Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      post "/gateway/weather",    to: "gateway#weather"
      post "/gateway/stats",      to: "gateway#stats"
      post "/gateway/analyze",    to: "gateway#analyze"
    end
  end

  get "/health", to: proc { [200, {}, [{ status: "ok" }.to_json]] }
end