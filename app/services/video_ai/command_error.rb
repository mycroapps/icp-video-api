# frozen_string_literal: true

module VideoAi
  class CommandError < Error
    attr_reader :status, :stderr

    def initialize(message, status:, stderr: nil)
      super(message)
      @status = status
      @stderr = stderr
    end
  end
end
