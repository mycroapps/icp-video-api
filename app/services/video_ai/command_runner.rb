# frozen_string_literal: true

require 'open3'
require 'fileutils'

module VideoAi
  class CommandRunner
    def initialize(python:, project_root:, model_path:, lora_path:, input_json_path:, output_json_path:, log_path:)
      @python = python
      @project_root = project_root
      @model_path = model_path
      @lora_path = lora_path
      @input_json_path = input_json_path
      @output_json_path = output_json_path
      @log_path = log_path
    end

    def call
      FileUtils.mkdir_p(File.dirname(log_path))

      stderr_output = +''
      status = nil

      Open3.popen3(env, *command, chdir: project_root) do |stdin, stdout, stderr, wait_thr|
        stdin.close

        File.open(log_path, 'w') do |log|
          log.puts("$ #{command.join(' ')}")

          stdout_thread = Thread.new do
            stdout.each_line { |line| log.write(line) }
          end

          stderr_thread = Thread.new do
            stderr.each_line do |line|
              log.write(line)
              stderr_output << line
            end
          end

          stdout_thread.join
          stderr_thread.join

          status = wait_thr.value
        end
      end

      unless status&.success?
        raise CommandError.new('Video inference command failed', status: status&.exitstatus || -1, stderr: stderr_output.strip)
      end

      output_json_path
    end

    private

    attr_reader :python, :project_root, :model_path, :lora_path, :input_json_path, :output_json_path, :log_path

    def env
      { 'PYTHONUNBUFFERED' => '1' }
    end

    def command
      [
        python,
        File.join(project_root, 'inference.py'),
        '--model-path', model_path,
        '--lora-path', lora_path,
        '--test-json', input_json_path,
        '--output-name', output_json_path
      ]
    end
  end
end
