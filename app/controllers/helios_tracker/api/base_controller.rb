# frozen_string_literal: true

module HeliosTracker
  module Api
    class BaseController < ActionController::API
      before_action :authenticate_api!

      private

      def authenticate_api!
        api_key = ENV['HELIOS_TRACKER_API_KEY']

        if api_key.blank?
          raise "No HELIOS_TRACKER_API_KEY set in environment. Set this in your .env or production config."
        end

        header_token = request.headers['Authorization']&.sub(/^Bearer\s+/, '')

        if header_token != api_key && params[:api_key] != api_key
          render json: { error: 'Unauthorized' }, status: :unauthorized
        end
      end

      def query_start
        params[:query_start]
      end

      def require_query_start!
        if query_start.blank?
          render json: { error: 'No `query_start` date specified' }, status: :bad_request
          false
        else
          true
        end
      end
    end
  end
end
