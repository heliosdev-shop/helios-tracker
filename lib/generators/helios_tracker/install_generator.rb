require 'rails/generators'
require 'rails/generators/migration'

module HeliosTracker
  class InstallGenerator < Rails::Generators::Base
    include Rails::Generators::Migration

    source_root File.expand_path('templates', __dir__)

    class_option :user_class, type: :string, default: "User",
      desc: "The name of your User model class"

    class_option :skip_utm, type: :boolean, default: false,
      desc: "Skip Universal Track Manager installation"

    def self.next_migration_number(path)
      # Find the highest existing migration number and increment by 1,
      # avoiding collisions with UTM migrations created in the same second.
      existing = Dir.glob("#{path}/[0-9]*_*.rb").map { |f| File.basename(f).split("_", 2).first.to_i }
      candidate = Time.now.utc.strftime("%Y%m%d%H%M%S").to_i
      [candidate, *existing].max + 1
    end

    def install_universal_track_manager
      if options[:skip_utm]
        say "Skipping Universal Track Manager installation (--skip-utm)", :yellow
        return
      end

      if File.exist?("config/initializers/universal_track_manager.rb")
        say "Universal Track Manager initializer already exists, skipping UTM install", :yellow
      else
        say "Installing Universal Track Manager...", :green
        generate "universal_track_manager:install"
      end
    end

    def add_utm_concern_to_application_controller
      if options[:skip_utm]
        say "Skipping UTM concern injection (--skip-utm)", :yellow
        return
      end

      app_controller = "app/controllers/application_controller.rb"
      if File.exist?(app_controller)
        content = File.read(app_controller)
        if content.include?("UniversalTrackManagerConcern")
          say "UniversalTrackManagerConcern already included in ApplicationController", :yellow
        else
          inject_into_class app_controller, "ApplicationController",
            "  include UniversalTrackManagerConcern\n"
          say "Added UniversalTrackManagerConcern to ApplicationController", :green
        end
      else
        say "Could not find #{app_controller} — please add `include UniversalTrackManagerConcern` manually", :red
      end
    end

    def add_helios_tracker_concern_to_application_controller
      app_controller = "app/controllers/application_controller.rb"
      if File.exist?(app_controller)
        content = File.read(app_controller)
        if content.include?("HeliosTrackerConcern")
          say "HeliosTrackerConcern already included in ApplicationController", :yellow
        else
          inject_into_class app_controller, "ApplicationController",
            "  include HeliosTrackerConcern\n"
          say "Added HeliosTrackerConcern to ApplicationController", :green
        end
      else
        say "Could not find #{app_controller} — please add `include HeliosTrackerConcern` manually", :red
      end
    end

    def create_add_hmid_to_visits_migration
      migration_template "add_hmid_to_visits.rb.erb",
        "db/migrate/add_hmid_to_visits.rb"
    end

    def create_blocked_emails_migration
      migration_template "create_blocked_emails.rb.erb",
        "db/migrate/create_blocked_emails.rb"
    end

    def create_initializer
      @user_class = options[:user_class]
      template "helios_tracker.rb.erb", "config/initializers/helios_tracker.rb"
    end

    def mount_engine_routes
      route_file = "config/routes.rb"
      content = File.read(route_file)
      if content.include?("mount HeliosTracker::Engine")
        say "HeliosTracker engine already mounted in routes", :yellow
      else
        route "mount HeliosTracker::Engine, at: '/'"
        say "Mounted HeliosTracker::Engine at '/' in routes", :green
      end
    end

    def print_post_install
      say ""
      say "=" * 60, :green
      say "Helios Tracker installed successfully!", :green
      say "=" * 60, :green
      say ""
      say "Next steps:", :yellow
      say "  1. Run `rails db:migrate`"
      say "  2. Set HELIOS_TRACKER_API_KEY in your environment (.env or production config)"
      say "  3. Edit config/initializers/helios_tracker.rb to configure your user scope and fields"
      say "  4. Your API endpoints are now available at:"
      say "     GET /api/all_users.json"
      say "     GET /api/all_visits.json"
      say "     GET /api/blocked_emails.json"
      say ""
    end
  end
end
