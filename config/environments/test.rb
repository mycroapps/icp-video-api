# frozen_string_literal: true

require 'active_support/core_ext/integer/time'

Rails.application.configure do
  config.cache_classes = true
  config.eager_load = false

  config.public_file_server.enabled = true
  config.active_support.deprecation = :stderr
  config.action_dispatch.show_exceptions = false

  config.log_level = :debug
end
