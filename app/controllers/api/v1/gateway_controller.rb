# app/controllers/api/v1/gateway_controller.rb
module Api
  module V1
    class GatewayController < ApplicationController
      before_action :validate_content_type
      rescue_from ActionController::ParameterMissing, with: :handle_missing_param

      def weather
        result = WeatherService.process(weather_params.to_h.symbolize_keys)
        render_result(result)
      end

      def stats
        result = StatsProcessorService.process(stats_params.to_h.symbolize_keys)
        render_result(result)
      end

      def analyze
        result = TextAnalyzerService.process(analyze_params.to_h.symbolize_keys)
        render_result(result)
      end

      private

      def render_result(result)
        if result.success
          render json: { status: "success", data: result.data }, status: :ok
        else
          render json: { status: "error", message: result.error }, status: :unprocessable_entity
        end
      end

      def validate_content_type
        unless request.content_type&.include?("application/json")
          render json: { error: "Content-Type must be application/json" }, status: :unsupported_media_type
        end
      end

      def handle_missing_param(e)
        render json: { error: "Missing parameter: #{e.param}" }, status: :bad_request
      end

      def weather_params
        params.require(:data).permit(:city, :temperature, :unit)
      end

      def stats_params
        params.require(:data).permit(:label, numbers: [])
      end

      def analyze_params
        params.require(:data).permit(:text, transformations: [])
      end
    end
  end
end