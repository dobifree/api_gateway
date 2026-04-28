# app/services/stats_processor_service.rb
class StatsProcessorService
  Result = Data.define(:success, :data, :error)

  def self.process(payload)
    new(payload).process
  end

  def initialize(payload)
    @numbers = payload[:numbers]
    @label   = payload[:label]
  end

  def process
    return Result.new(success: false, data: nil, error: "Numbers array is required") unless @numbers.is_a?(Array)
    return Result.new(success: false, data: nil, error: "Array cannot be empty") if @numbers.empty?
    return Result.new(success: false, data: nil, error: "All elements must be numeric") unless all_numeric?

    Result.new(success: true, data: computed_stats, error: nil)
  end

  private

  def all_numeric? = @numbers.all? { |n| n.is_a?(Numeric) }

  def sorted = @numbers.sort

  def computed_stats
    n = @numbers.length.to_f
    {
      label:      @label || "dataset",
      count:      @numbers.length,
      sum:        @numbers.sum.round(4),
      mean:       (@numbers.sum / n).round(4),
      median:     calculate_median,
      mode:       calculate_mode,
      min:        sorted.first,
      max:        sorted.last,
      range:      (sorted.last - sorted.first).round(4),
      variance:   calculate_variance.round(4),
      std_dev:    Math.sqrt(calculate_variance).round(4),
      percentiles: { p25: percentile(25), p75: percentile(75), p90: percentile(90) },
      processed_at: Time.current.iso8601
    }
  end

  def calculate_median
    mid = sorted.length / 2
    sorted.length.odd? ? sorted[mid] : ((sorted[mid - 1] + sorted[mid]) / 2.0).round(4)
  end

  def calculate_mode
    freq = @numbers.tally
    max_freq = freq.values.max
    freq.select { |_, v| v == max_freq }.keys
  end

  def calculate_variance
    mean = @numbers.sum / @numbers.length.to_f
    @numbers.sum { |n| (n - mean)**2 } / @numbers.length.to_f
  end

  def percentile(p)
    idx = (p / 100.0 * (sorted.length - 1)).round
    sorted[idx]
  end
end