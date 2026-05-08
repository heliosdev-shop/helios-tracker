# frozen_string_literal: true

module HeliosTracker
  module Api
    class BlockedEmailsController < BaseController
      def index
        return unless require_query_start!

        config = HeliosTracker.config

        if config.blocked_email_scope.nil?
          render json: []
          return
        end

        records = config.blocked_email_scope.call(query_start, params)
        render json: records.map { |record| config.serialize_record(record, config.blocked_email_fields) }
      end
    end
  end
end
