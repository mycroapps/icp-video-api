# frozen_string_literal: true

require 'open-uri'
require 'fileutils'

module VideoAi
  class Downloader
    def initialize(url:, destination_path:)
      @url = url
      @destination_path = destination_path
    end

    def call
      FileUtils.mkdir_p(File.dirname(destination_path))

      URI.open(url) do |source|
        File.open(destination_path, 'wb') do |target|
          IO.copy_stream(source, target)
        end
      end

      destination_path
    rescue OpenURI::HTTPError, SocketError, IOError => e
      raise DownloadError, "Failed to download video: #{e.message}"
    end

    private

    attr_reader :url, :destination_path
  end
end
