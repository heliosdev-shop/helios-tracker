$:.push File.expand_path("lib", __dir__)

# Maintain your gem's version:
require "helios_tracker/version"

# Describe your gem and declare its dependencies:
Gem::Specification.new do |spec|
  spec.name        = "helios-tracker"
  spec.require_paths = ["lib"]
  spec.version     = HeliosTracker::Version::CURRENT
  spec.license     = 'MIT'
  spec.date        = Time.now.strftime("%Y-%m-%d")
  spec.summary     = "Implements Helios Crusader Email Tracking https://heliosflow.ai/"
  spec.description = "Tracks click rates, signups, logins, and daily app interactions via REST API. Targets automatically move from cold to warm or warm to hot as they engage — increasing Crusader send frequency in real time."
  spec.authors     = ["Jason Fleetwood-Boldt"]
  spec.email       = 'jason@heliosflow.ai'

  spec.files         = Dir.chdir(File.expand_path('..', __FILE__)) do
    files = `git ls-files -z`.split("\x0").reject { |f| f.match(%r{^(test|spec|features|dummy)}) || f.match(%r{(gemspec|gem)$}) }
    files
  end

  spec.add_runtime_dependency "rails",  '> 5.1'
  spec.homepage    = 'https://heliosflow.ai?utm_source=rubygems.org&utm_campaign=rubygems_link'
  spec.metadata    = { "source_code_uri" => "https://github.com/heliosdev-shop/helios-tracker",
                       "homepage" => "https://heliosflow.ai?utm_source=rubygems.org&utm_campaign=rubygems_link" }

  spec.add_dependency 'ffaker', "~> 2.16"
  spec.add_dependency 'universal-track-manager', "~> 0.9"

  spec.post_install_message = <<~MSG
    ---------------------------------------------
    Welcome to Helios Tracker!

    To get started, run:
      rails generate helios_tracker:install
      rails db:migrate

    Then set your API key in your environment:
      HELIOS_TRACKER_API_KEY=your_secret_key_here

    Edit config/initializers/helios_tracker.rb to configure
    your user scope, fields, and visit tracking.
    ---------------------------------------------
  MSG
end
