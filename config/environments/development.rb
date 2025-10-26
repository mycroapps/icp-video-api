# frozen_string_literal: true

require 'active_support/core_ext/integer/time'

Rails.application.configure do
  config.enable_reloading = true
  config.cache_classes = false
  config.eager_load = false

  config.consider_all_requests_local = true
  config.server_timing = true

  config.public_file_server.enabled = true

  config.active_record.migration_error = :page_load
  config.active_record.verbose_query_logs = true

  config.action_controller.raise_on_missing_callback_actions = true

  config.log_level = :debug
  config.log_tags = [:request_id]
end
