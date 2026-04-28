class AuthMiddleware
    EXCLUDED_PATHS = ["/health"].freeze
    SECRET = Rails.application.secret_key_base
    def initialize(app)
        @app = app
    end

    def call(env)
        request = Rack::Request.new(env)
        return @app.call(env) if EXCLUDED_PATHS.include?(request.path)

        token = extract_token(request)
        return unauthorized_response("Missing token") unless token

        payload = decode_token(token)
        return unauthorized_response("Invalid or expired token") unless payload

        env["current_user_id"] = payload["user_id"]
        @app.call(env)
    end

    private

    def extract_token(request)
        header = request.get_header("HTTP_AUTHORIZATION")
        header&.split(" ")&.last
    end

    def decode_token(token)
        decoded = JWT.decode(token, SECRET, true, algorithm: "HS256")
        decoded.first
    rescue JWT::DecodeError
        nil
    end

    def unauthorized_response(message)
        body = { error: "Unauthorized", message: message }.to_json
        [401, { "Content-Type" => "application/json" }, [body]]
    end
end