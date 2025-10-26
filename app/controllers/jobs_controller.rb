# frozen_string_literal: true

class JobsController < ApplicationController
  before_action :set_job, only: %i[run show]

  def create
    job = VideoJob.new(job_params)
    if job.save
      render json: { job_id: job.id }, status: :accepted
    else
      render json: { errors: job.errors.full_messages }, status: :unprocessable_entity
    end
  rescue ActionController::ParameterMissing => e
    render json: { errors: [e.message] }, status: :unprocessable_entity
  end

  def run
    return if performed?

    if @job.may_enqueue?
      VideoInferenceJob.perform_later(@job.id)
      @job.update!(status: :queued, queued_at: Time.current)
    end

    render json: job_payload(@job)
  end

  def show
    return if performed?

    render json: job_payload(@job)
  end

  private

  def set_job
    @job = VideoJob.find(params.require(:job_id))
  rescue ActionController::ParameterMissing
    render json: { error: 'job_id is required' }, status: :unprocessable_entity
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Job not found' }, status: :not_found
  end

  def job_params
    {
      input_url: params.require(:url),
      duration: params[:duration],
      video_identifier: params[:video_id]
    }.compact
  end

  def job_payload(job)
    {
      job_id: job.id,
      status: job.status,
      input_url: job.input_url,
      queued_at: job.queued_at,
      started_at: job.started_at,
      finished_at: job.finished_at,
      duration: job.duration,
      result: job.result_payload,
      error: job.error_message,
      log_path: job.log_path,
      input_json_path: job.input_json_path,
      output_json_path: job.output_json_path
    }
  end
end
