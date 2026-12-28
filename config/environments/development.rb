Rails.application.configure do
  config.enable_reloading = true
  config.eager_load = false
  config.active_storage.service = :local
  config.consider_all_requests_local = true
  config.server_timing = true
  config.cache_store = :memory_store
  config.action_controller.perform_caching = false
  config.active_support.deprecation = :log
  config.active_record.migration_error = :page_load
  config.active_record.verbose_query_logs = true
  config.hosts.clear
end
