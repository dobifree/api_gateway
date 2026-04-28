# app/services/weather_service.rb
class WeatherService
  Result = Data.define(:success, :data, :error)

  VALID_UNITS = %w[celsius fahrenheit kelvin].freeze

  def self.process(payload)
    new(payload).process
  end

  def initialize(payload)
    @city     = payload[:city]
    @temp_raw = payload[:temperature]
    @unit     = payload.fetch(:unit, "celsius").downcase
  end

  def process
    return Result.new(success: false, data: nil, error: "City is required") if @city.blank?
    return Result.new(success: false, data: nil, error: "Invalid unit") unless VALID_UNITS.include?(@unit)
    return Result.new(success: false, data: nil, error: "Temperature must be numeric") unless @temp_raw.is_a?(Numeric)

    Result.new(success: true, data: transformed_data, error: nil)
  end

  private

  def transformed_data
    {
      city:        @city.strip.titleize,
      temperature: {
        original: { value: @temp_raw, unit: @unit },
        celsius:    to_celsius.round(2),
        fahrenheit: to_fahrenheit.round(2),
        kelvin:     to_kelvin.round(2)
      },
      comfort_level: comfort_level(to_celsius),
      processed_at:  Time.current.iso8601
    }
  end

  def to_celsius
    case @unit
    when "celsius"    then @temp_raw.to_f
    when "fahrenheit" then (@temp_raw.to_f - 32) * 5.0 / 9.0
    when "kelvin"     then @temp_raw.to_f - 273.15
    end
  end

  def to_fahrenheit = to_celsius * 9.0 / 5.0 + 32
  def to_kelvin     = to_celsius + 273.15

  def comfort_level(celsius)
    case celsius
    when ...0       then "freezing"
    when 0...15     then "cold"
    when 15...22    then "comfortable"
    when 22...30    then "warm"
    else                 "hot"
    end
  end
end