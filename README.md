# API Gateway — Ruby 4 + Rails 8

> Your first pure API in Rails: a gateway that receives data, transforms it, and returns it processed.

---

## What is this?

This project is an **API Gateway** built with Rails 8 in pure API mode (no views, no HTML — JSON only).

An API Gateway is like an **intelligent front door**: it receives an HTTP request, validates it, processes it, and returns the transformed result. In the real world, gateways are used to centralize authentication, rate limiting, logging, and routing toward multiple internal services.

In this project the gateway has three responsibilities:
- Transform weather data (unit conversion, comfort level)
- Process statistics from numeric arrays (mean, median, standard deviation, etc.)
- Analyze text (transformations, sentiment analysis, word frequency)

---

## Stack

| Technology | Version | Role |
|---|---|---|
| Ruby | 4.0.3 | Language |
| Rails | 8.1.3 | API Framework |
| SQLite | 3 | Database (test/dev) |
| JWT | — | Stateless authentication |
| Rack::Attack | — | Rate limiting |
| RSpec Rails | — | Testing |

---

## Installation

### 1. Prerequisites

You need `rbenv` installed. If you don't have it:

```bash
# macOS
brew install rbenv

# Linux
curl -fsSL https://rbenv.installer.io | bash
```

### 2. Install Ruby 4.0.3

```bash
# Update rbenv and ruby-build so they know about Ruby 4
cd ~/.rbenv && git pull
cd ~/.rbenv/plugins/ruby-build && git pull

# Install Ruby 4.0.3
rbenv install 4.0.3
rbenv global 4.0.3

# Verify
ruby -v
# => ruby 4.0.3
```

### 3. Install Rails 8.1.3

```bash
gem install rails -v 8.1.3
rbenv rehash

rails -v
# => Rails 8.1.3
```

### 4. Clone and set up the project

```bash
git clone <repo>
cd api_gateway

# Pin Ruby 4 locally for this project
rbenv local 4.0.3

# Install dependencies
bundle install

# Create and migrate the database
rails db:create db:migrate
```

---

## Project structure explained

```
api_gateway/
│
├── app/
│   ├── controllers/
│   │   └── api/v1/
│   │       └── gateway_controller.rb   ← Receives HTTP requests
│   │
│   ├── middleware/
│   │   └── auth_middleware.rb          ← Intercepts EVERY request before the controller
│   │
│   └── services/
│       ├── weather_service.rb          ← Weather transformation logic
│       ├── stats_processor_service.rb  ← Statistics logic
│       └── text_analyzer_service.rb    ← Text analysis logic
│
├── config/
│   ├── routes.rb                       ← Defines which URLs exist
│   └── initializers/
│       ├── rack_attack.rb              ← Configures the rate limiter
│       └── middlewares.rb              ← Registers the auth middleware
│
└── spec/
    ├── requests/api/v1/
    │   └── gateway_spec.rb             ← Integration tests (real HTTP)
    ├── services/
    │   └── stats_processor_service_spec.rb ← Service unit tests
    └── support/
        └── auth_helpers.rb             ← Helpers to generate JWT tokens in tests
```

---

## Endpoints explained

### `POST /api/v1/gateway/weather`

Receives raw weather data and transforms it.

**Request:**
```json
{
  "data": {
    "city": "lima",
    "temperature": 32,
    "unit": "fahrenheit"
  }
}
```

**Response:**
```json
{
  "status": "success",
  "data": {
    "city": "Lima",
    "temperature": {
      "original": { "value": 32, "unit": "fahrenheit" },
      "celsius": 0.0,
      "fahrenheit": 32.0,
      "kelvin": 273.15
    },
    "comfort_level": "cold",
    "processed_at": "2026-04-27T10:00:00Z"
  }
}
```

**Required headers:**
```
Authorization: Bearer <your_jwt_token>
Content-Type: application/json
```

---

### `POST /api/v1/gateway/stats`

Processes an array of numbers and returns complete statistics.

**Request:**
```json
{
  "data": {
    "numbers": [1, 2, 3, 4, 5, 5, 6],
    "label": "my_dataset"
  }
}
```

**Response:**
```json
{
  "status": "success",
  "data": {
    "label": "my_dataset",
    "count": 7,
    "sum": 26.0,
    "mean": 3.7143,
    "median": 4,
    "mode": [5],
    "min": 1,
    "max": 6,
    "range": 5.0,
    "variance": 2.4898,
    "std_dev": 1.5779,
    "percentiles": { "p25": 2, "p75": 5, "p90": 6 },
    "processed_at": "2026-04-27T10:00:00Z"
  }
}
```

---

### `POST /api/v1/gateway/analyze`

Analyzes text and applies configurable transformations.

**Available transformations:** `uppercase`, `lowercase`, `titleize`, `reverse`, `word_count`, `sentiment`

**Request:**
```json
{
  "data": {
    "text": "Ruby on Rails is a great framework.",
    "transformations": ["uppercase", "sentiment", "word_count"]
  }
}
```

**Response:**
```json
{
  "status": "success",
  "data": {
    "original": "Ruby on Rails is a great framework.",
    "length": 35,
    "words": 6,
    "sentences": 1,
    "uppercase": "RUBY ON RAILS IS A GREAT FRAMEWORK.",
    "sentiment": {
      "score": 1,
      "label": "positive",
      "positive": 1,
      "negative": 0
    },
    "word_count": { "rails": 1, "ruby": 1, "great": 1, "framework": 1 },
    "processed_at": "2026-04-27T10:00:00Z"
  }
}
```

---

## Error responses

| Status | Meaning | When it occurs |
|---|---|---|
| `401 Unauthorized` | No authentication | Token missing, invalid, or expired |
| `415 Unsupported Media Type` | Wrong content type | Missing `Content-Type: application/json` |
| `422 Unprocessable Content` | Invalid data | Missing city, empty array, invalid transformation |
| `429 Too Many Requests` | Rate limit exceeded | More than 10 requests/minute from the same IP |

**Error format:**
```json
{
  "status": "error",
  "message": "City is required"
}
```

---

## How to generate a JWT token for testing

You can generate one from the Rails console:

```bash
rails console

# Inside the console:
secret = Rails.application.secret_key_base
payload = { user_id: 1, exp: 1.hour.from_now.to_i }
token = JWT.encode(payload, secret, "HS256")
puts token
```

Or test directly with curl using the generated token:

```bash
curl -X POST http://localhost:3000/api/v1/gateway/weather \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <token_here>" \
  -d '{"data": {"city": "Lima", "temperature": 25, "unit": "celsius"}}'
```

---

## Testing

The project uses **RSpec** with two types of tests:

### Request specs (integration)
Test the full flow: from the HTTP request to the JSON response. Rails spins up a real test server and executes real requests.

```bash
bundle exec rspec spec/requests/ --format documentation
```

### Service unit specs
Test each Service Object in isolation, with no HTTP involved. Faster and more precise.

```bash
bundle exec rspec spec/services/ --format documentation
```

### Run the full suite

```bash
bundle exec rspec --format documentation
```

Expected output:
```
Api::V1::Gateway
  POST /api/v1/gateway/weather
    with valid payload
      returns status 200              ✓
      transforms the city to titlecase ✓
      ...
  POST /api/v1/gateway/stats
    with valid payload
      returns 200                     ✓
      returns count                   ✓
      ...

35 examples, 0 failures
```

### Why is Rack::Attack disabled in test?

The rate limiter blocks after 10 requests. Tests fire many requests in sequence, which would trigger 429s and cause correctly-written tests to fail. So it's disabled only in the `test` environment:

```ruby
Rack::Attack.enabled = !Rails.env.test?
```

In `development` and `production` it is fully active.

---

## Full flow of a successful request

```
1. Client sends POST /api/v1/gateway/weather
   with headers: Authorization: Bearer <token>
                 Content-Type: application/json
   with body:    { "data": { "city": "lima", "temperature": 25 } }

2. AuthMiddleware intercepts the request
   → extracts the token from the Authorization header
   → decodes it with JWT and Rails' secret_key_base
   → if valid, adds user_id to the Rack env and continues
   → if invalid, returns 401 immediately — controller never runs

3. Rails routes the request to GatewayController#weather
   → validates that Content-Type is application/json
   → extracts permitted parameters with strong parameters

4. The controller calls WeatherService.process(params)
   → validates that city is not blank
   → validates that temperature is numeric
   → converts to all three unit systems
   → calculates the comfort_level
   → returns Result.new(success: true, data: {...})

5. The controller renders the response
   → render json: { status: "success", data: result.data }
   → Rails automatically serializes the Hash to JSON

6. Client receives 200 OK with the processed JSON
```

---

## Suggested next steps

- **Add coverage with SimpleCov** — measure what percentage of the code is covered by tests
- **Structured logging** — log every request with `ActiveSupport::TaggedLogging`
- **`/batch` endpoint** — process multiple requests in a single call using `Ractor` (true parallelism in Ruby 4)
- **Result caching** — avoid recalculating the same dataset with `Rails.cache`
- **Database-backed authentication** — persist real users instead of accepting any valid token
- **API docs with rswag** — auto-generate Swagger/OpenAPI from your specs

---

## Quick command reference

```bash
# Start development server
rails server

# Open interactive console
rails console

# Run all tests
bundle exec rspec

# Run only request specs
bundle exec rspec spec/requests/

# Run only unit specs
bundle exec rspec spec/services/

# List all available routes
rails routes

# Inspect the full middleware stack
rails middleware
```