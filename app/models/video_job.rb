# frozen_string_literal: true

class VideoJob < ApplicationRecord
  STATUSES = {
    pending: 'pending',
    queued: 'queued',
    running: 'running',
    finished: 'finished',
    error: 'error'
  }.freeze

  enum :status, STATUSES, prefix: true

  validates :input_url, presence: true
  validates :status, inclusion: { in: STATUSES.values }

  before_validation :assign_defaults, on: :create

  def may_enqueue?
    status_pending? || status_error?
  end

  def duration_string
    duration.presence || '00:00'
  end

  private

  def assign_defaults
    self.status ||= STATUSES[:pending]
    self.video_identifier ||= SecureRandom.alphanumeric(10)
  end
end
