# frozen_string_literal: true

require 'fileutils'
require 'uri'

module VideoAi
  class Runner
    attr_reader :video_job, :workspace_path, :input_json_path, :output_json_path, :log_path, :video_path

    def initialize(video_job)
      @video_job = video_job
      @workspace_path = Rails.root.join('storage', 'jobs', video_job.id)
      @input_json_path = workspace_path.join('input.json').to_s
      @output_json_path = workspace_path.join('output.json').to_s
      @log_path = workspace_path.join('run.log').to_s
      @video_path = workspace_path.join(video_filename).to_s
    end

    def call
      FileUtils.mkdir_p(workspace_path)

      downloaded_path = Downloader.new(url: video_job.input_url, destination_path: video_path).call
      duration_value = video_job.duration.presence || Metadata.new(downloaded_path).duration_string || '00:00'
      video_job.update!(duration: duration_value) if video_job.duration.blank? && duration_value.present?

      InputBuilder.new(
        video_job: video_job,
        duration_string: duration_value,
        video_path: downloaded_path,
        input_json_path: input_json_path
      ).call

      CommandRunner.new(
        python: Rails.configuration.x.video_ai.python_executable,
        project_root: Rails.configuration.x.video_ai.project_root,
        model_path: Rails.configuration.x.video_ai.model_path,
        lora_path: Rails.configuration.x.video_ai.lora_path,
        input_json_path: input_json_path,
        output_json_path: output_json_path,
        log_path: log_path
      ).call

      ResultParser.new(output_json_path).call
    end

    private

    def video_filename
      extension = File.extname(URI.parse(video_job.input_url).path)
      extension = '.mp4' if extension.empty?
      "video#{extension}"
    rescue URI::InvalidURIError
      'video.mp4'
    end
  end
end
