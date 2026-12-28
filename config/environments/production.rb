Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true
  config.active_storage.service = :local
  config.consider_all_requests_local = false
  config.assume_ssl = true
  config.force_ssl = true
  config.log_tags = [:request_id]
  config.logger = ActiveSupport::TaggedLogging.logger(STDOUT)
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")
  config.active_record.dump_schema_after_migration = false
  config.public_file_server.enabled = true
  app_host = ENV["APP_HOST"].presence || ENV["RENDER_EXTERNAL_HOSTNAME"].presence
  raise "Configure APP_HOST or RENDER_EXTERNAL_HOSTNAME" unless app_host
  config.hosts << app_host
  config.host_authorization = { exclude: ->(request) { request.path == "/up" } }
  config.secret_key_base = ENV.fetch("SECRET_KEY_BASE")
end
