# frozen_string_literal: true

class VideoInferenceJob < ApplicationJob
  queue_as :default

  def perform(video_job_id)
    video_job = nil

    video_job = VideoJob.find(video_job_id)
    return if video_job.status_finished?

    video_job.update!(status: :running, started_at: Time.current)

    runner = VideoAi::Runner.new(video_job)
    result = runner.call

    video_job.update!(
      status: :finished,
      finished_at: Time.current,
      result_payload: result,
      input_json_path: runner.input_json_path,
      output_json_path: runner.output_json_path,
      log_path: runner.log_path
    )
  rescue StandardError => e
    Rails.logger.error("VideoInferenceJob failed: #{e.class} - #{e.message}\n#{Array(e.backtrace).join("\n")}")
    video_job&.update!(status: :error, error_message: e.message, finished_at: Time.current)
    raise
  end
end
