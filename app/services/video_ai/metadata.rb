# frozen_string_literal: true

require 'open3'

module VideoAi
  class Metadata
    def initialize(video_path)
      @video_path = video_path
    end

    def duration_string
      seconds = duration_in_seconds
      return '00:00' unless seconds

      minutes = (seconds / 60).floor
      secs = (seconds % 60).round
      format('%02d:%02d', minutes, secs)
    end

    private

    attr_reader :video_path

    def duration_in_seconds
      stdout, _stderr, status = Open3.capture3(ffprobe_command)
      return unless status.success?

      stdout.to_f
    rescue Errno::ENOENT
      nil
    end

    def ffprobe_command
      %(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "#{video_path}")
    end
  end
end
