require Rails.root.join("app/middleware/auth_middleware")
Rails.application.config.middleware.use AuthMiddleware
