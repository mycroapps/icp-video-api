# frozen_string_literal: true

require 'json'
require 'fileutils'

module VideoAi
  class InputBuilder
    def initialize(video_job:, duration_string:, video_path:, input_json_path:)
      @video_job = video_job
      @duration_string = duration_string
      @video_path = video_path
      @input_json_path = input_json_path
    end

    def call
      FileUtils.mkdir_p(File.dirname(input_json_path))
      File.write(input_json_path, JSON.pretty_generate([payload]))
      input_json_path
    end

    private

    attr_reader :video_job, :duration_string, :video_path, :input_json_path

    def payload
      {
        video_id: video_job.video_identifier,
        duration_string: duration_string,
        video_path: video_path
      }
    end
  end
end
