# spec/spec_helper.rb (añadir en support)
# spec/support/auth_helpers.rb
module AuthHelpers
  SECRET = Rails.application.secret_key_base

  def generate_token(user_id: 1, exp: 1.hour.from_now)
    payload = { user_id: user_id, exp: exp.to_i }
    JWT.encode(payload, SECRET, "HS256")
  end

  def auth_headers(token = generate_token)
    { "Authorization" => "Bearer #{token}", "Content-Type" => "application/json" }
  end
end

RSpec.configure do |config|
  config.include AuthHelpers, type: :request
end