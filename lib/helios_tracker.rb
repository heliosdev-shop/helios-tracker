require "helios_tracker/version"
require "helios_tracker/configuration"

# UTM's entry point (universal-track-manager.rb) loads models before defining
# the module, which breaks on Rails 8+. We pre-define the module so models
# can reference UniversalTrackManager:: constants, then load the full entry
# point which brings in models, concerns, and finally reopens the module
# to add .configure and friends.
module UniversalTrackManager; end unless defined?(UniversalTrackManager)
require "universal-track-manager"

module HeliosTracker
  class << self
    attr_accessor :configuration

    def configure
      self.configuration ||= Configuration.new
      yield(configuration)
    end

    def config
      configuration || Configuration.new
    end
  end
end

require "helios_tracker/engine" if defined?(Rails::Engine)
