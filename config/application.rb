require_relative "boot"
require "rails/all"
Bundler.require(*Rails.groups)
module CobroFlow
  class Application < Rails::Application
    config.load_defaults 8.0
    config.time_zone = "Santiago"
    config.active_job.queue_adapter = :async
    config.i18n.default_locale = :es
    config.i18n.available_locales = [:es, :en]
    config.i18n.fallbacks = [:en]
    config.autoload_lib(ignore: %w[assets tasks])
    config.generators.system_tests = nil
  end
end
