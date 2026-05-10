module HeliosTracker
  class Configuration
    # Required: the User class name as a string, e.g. "User"
    attr_accessor :user_class_name

    # Required: a lambda that receives (query_start, params) and returns an
    # ActiveRecord relation of user records to expose via the API.
    #
    # Example:
    #   config.user_scope = ->(query_start, params) {
    #     User.where.not(email: "")
    #         .where("updated_at > ?", query_start)
    #   }
    attr_accessor :user_scope

    # Optional: a lambda that receives (query_start, params) and returns an
    # ActiveRecord relation of visit records. Defaults to UTM visits with hmid.
    #
    # Example:
    #   config.visit_scope = ->(query_start, params) {
    #     UniversalTrackManager::Visit.where.not(hmid: nil)
    #         .where("updated_at > ?", query_start)
    #   }
    attr_accessor :visit_scope

    # Optional: a lambda that receives (query_start, params) and returns an
    # ActiveRecord relation of blocked email records.
    #
    # Example:
    #   config.blocked_email_scope = ->(query_start, params) {
    #     BlockedEmail.where("created_at > ?", query_start)
    #   }
    attr_accessor :blocked_email_scope

    # Optional user fields — map API field names to model attributes or lambdas.
    # :email is always required and included automatically.
    #
    # IMPORTANT: All numeric data points (login_count, accounts_owned_count,
    # app_open_days_count, etc.) must return CUMULATIVE LIFETIME TOTALS,
    # not counts within the query_start window. Helios stores the cumulative
    # value and derives points from the delta between successive pulls.
    #
    # Example:
    #   config.user_fields = {
    #     email:                      :email,
    #     created_at:                 :created_at,
    #     source_ip:                  ->(user) { user.try(:source_ip) },
    #     first_unconfirmed_visit_id: :first_unconfirmed_visit_id,
    #     login_attempt_count:        :login_attempt_count,
    #     login_count:                ->(user) { user.sign_in_count },
    #     accounts_owned_count:       ->(user) { user.accounts_owned_count },
    #     free_accounts_count:        ->(user) { user.free_accounts_count },
    #     unsubscribe_nonce:          :unsubscribe_nonce,
    #     app_open_days_count:        ->(user) { user.app_opens.count },
    #   }
    attr_accessor :user_fields

    # Optional visit fields — map API field names to model attributes or lambdas.
    # :hmid is always required and included automatically.
    #
    # Example:
    #   config.visit_fields = {
    #     hmid:                   :hmid,
    #     visited_download_page:  ->(visit) { visit.visited_download_page? },
    #   }
    attr_accessor :visit_fields

    # Optional blocked email fields — map API field names to model attributes or lambdas.
    # :email and :source are always required and included automatically.
    #
    # Example:
    #   config.blocked_email_fields = {
    #     email:      :email,
    #     source:     :source,
    #     created_at: :created_at,
    #   }
    attr_accessor :blocked_email_fields

    # Optional: the class name for blocked emails, e.g. "BlockedEmail"
    attr_accessor :blocked_email_class_name


    def initialize
      @user_class_name = "User"
      @blocked_email_class_name = nil

      @user_fields = {
        email: :email,
        created_at: :created_at,
      }

      @visit_fields = {
        hmid: :hmid,
      }

      @blocked_email_fields = {
        email: :email,
        source: :source,
        created_at: :created_at,
      }

      # Default scopes
      @user_scope = nil
      @visit_scope = nil
      @blocked_email_scope = nil
    end

    def user_class
      @user_class_name.constantize
    end

    def blocked_email_class
      return nil unless @blocked_email_class_name
      @blocked_email_class_name.constantize
    end

    # Serialize a single record using a fields hash.
    # Fields can be symbols (attribute names) or lambdas.
    def serialize_record(record, fields)
      fields.each_with_object({}) do |(key, mapping), hash|
        hash[key] = if mapping.respond_to?(:call)
                      mapping.call(record)
                    else
                      record.public_send(mapping)
                    end
      end
    end
  end
end
