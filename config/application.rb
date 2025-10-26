# frozen_string_literal: true

require_relative 'boot'

require 'rails/all'

Bundler.require(*Rails.groups)

module IcpVideoApi
  class Application < Rails::Application
    config.load_defaults 8.0
    config.api_only = true

    config.active_job.queue_adapter = :good_job

    config.x.video_ai.model_path = ENV.fetch('VIDEO_AI_MODEL_PATH', 'DAMO-NLP-SG/VideoLLaMA2.1-7B-AV')
    config.x.video_ai.lora_path = ENV.fetch('VIDEO_AI_LORA_PATH', 'ella0106/icp-video')
    config.x.video_ai.project_root = ENV.fetch('VIDEO_AI_PROJECT_ROOT', '/VideoLLaMA2')
    config.x.video_ai.python_executable = ENV.fetch('VIDEO_AI_PYTHON', 'python')

    config.generators do |g|
      g.orm :active_record, primary_key_type: :uuid
      g.test_framework nil
      g.assets false
      g.helper false
    end
  end
end
