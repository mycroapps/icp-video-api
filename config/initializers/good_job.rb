# frozen_string_literal: true

Rails.application.configure do
  config.good_job.execution_mode = :async_server
  config.good_job.enable_cron = false
  config.good_job.queues = { default: { max_threads: 3 } }
end
