# frozen_string_literal: true

module HeliosTracker
  module Api
    class AllUsersController < BaseController
      def index
        return unless require_query_start!

        config = HeliosTracker.config

        if config.user_scope.nil?
          render json: { error: 'HeliosTracker.user_scope is not configured' }, status: :internal_server_error
          return
        end

        users = config.user_scope.call(query_start, params)
        render json: users.map { |user| config.serialize_record(user, config.user_fields) }
      end
    end
  end
end
