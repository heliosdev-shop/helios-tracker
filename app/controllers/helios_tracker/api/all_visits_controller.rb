# frozen_string_literal: true

module HeliosTracker
  module Api
    class AllVisitsController < BaseController
      def index
        return unless require_query_start!

        config = HeliosTracker.config

        if config.visit_scope.nil?
          render json: { error: 'HeliosTracker.visit_scope is not configured' }, status: :internal_server_error
          return
        end

        visits = config.visit_scope.call(query_start, params)
        render json: visits.map { |visit| config.serialize_record(visit, config.visit_fields) }
      end
    end
  end
end
