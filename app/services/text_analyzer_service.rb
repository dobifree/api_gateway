# app/services/text_analyzer_service.rb
class TextAnalyzerService
  Result = Data.define(:success, :data, :error)

  TRANSFORMATIONS = %w[uppercase lowercase titleize reverse word_count sentiment].freeze

  def self.process(payload)
    new(payload).process
  end

  def initialize(payload)
    @text            = payload[:text]
    @transformations = Array(payload[:transformations])
  end

  def process
    return Result.new(success: false, data: nil, error: "Text is required") if @text.blank?

    invalid = @transformations - TRANSFORMATIONS
    if invalid.any?
      return Result.new(success: false, data: nil, error: "Invalid transformations: #{invalid.join(', ')}")
    end

    Result.new(success: true, data: analyzed_data, error: nil)
  end

  private

  def analyzed_data
    result = {
      original:  @text,
      length:    @text.length,
      words:     @text.split.length,
      sentences: @text.scan(/[.!?]/).length,
      processed_at: Time.current.iso8601
    }

    @transformations.each { |t| result[t.to_sym] = apply(t) }
    result
  end

  def apply(transformation)
    case transformation
    when "uppercase"   then @text.upcase
    when "lowercase"   then @text.downcase
    when "titleize"    then @text.titleize
    when "reverse"     then @text.reverse
    when "word_count"  then word_frequency
    when "sentiment"   then detect_sentiment
    end
  end

  def word_frequency
    @text.downcase.scan(/\w+/).tally.sort_by { |_, v| -v }.first(10).to_h
  end

  def detect_sentiment
    positive = %w[great good excellent amazing wonderful happy love best]
    negative = %w[bad terrible awful horrible sad hate worst poor]
    words = @text.downcase.scan(/\w+/)

    pos_count = words.count { |w| positive.include?(w) }
    neg_count = words.count { |w| negative.include?(w) }

    score = pos_count - neg_count
    {
      score:    score,
      label:    score > 0 ? "positive" : score < 0 ? "negative" : "neutral",
      positive: pos_count,
      negative: neg_count
    }
  end
end