# frozen_string_literal: true

require 'json'

module VideoAi
  class ResultParser
    def initialize(output_json_path)
      @output_json_path = output_json_path
    end

    def call
      return {} unless File.exist?(output_json_path)

      raw = JSON.parse(File.read(output_json_path))
      extract_payload(raw)
    rescue JSON::ParserError => e
      raise Error, "Failed to parse inference output: #{e.message}"
    end

    private

    attr_reader :output_json_path

    def extract_payload(raw)
      case raw
      when Array
        raw.first || {}
      when Hash
        raw
      else
        {}
      end
    end
  end
end
