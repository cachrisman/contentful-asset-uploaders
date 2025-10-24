# frozen_string_literal: true

module ContentfulUploader
  # Configuration options for the uploader
  class UploadOptions
    attr_accessor :space_id, :environment_id, :access_token, :directory, :files,
                  :concurrency, :dry_run, :verbose, :json_output, :publish

    def initialize(space_id:, environment_id: "master", access_token:, **options)
      @space_id = space_id
      @environment_id = environment_id
      @access_token = access_token
      @directory = options[:directory]
      @files = options[:files]
      @concurrency = options[:concurrency] || 5
      @dry_run = options[:dry_run] || false
      @verbose = options[:verbose] || false
      @json_output = options[:json_output] || false
      @publish = options[:publish] != false
    end
  end

  # Result of a single file upload
  class UploadResult
    attr_accessor :success, :asset_id, :url, :error, :file, :size, :status

    def initialize(success:, asset_id: nil, url: nil, error: nil, file: "", size: 0, status: :failed)
      @success = success
      @asset_id = asset_id
      @url = url
      @error = error
      @file = file
      @size = size
      @status = status
    end
  end

  # Overall upload statistics
  class UploadStats
    attr_accessor :total, :successful, :failed, :skipped, :duration

    def initialize(total: 0, successful: 0, failed: 0, skipped: 0, duration: 0.0)
      @total = total
      @successful = successful
      @failed = failed
      @skipped = skipped
      @duration = duration
    end
  end

  # Retry configuration options
  class RetryOptions
    attr_accessor :max_retries, :base_delay, :max_delay, :backoff_factor

    def initialize(max_retries: 3, base_delay: 1.0, max_delay: 30.0, backoff_factor: 2.0)
      @max_retries = max_retries
      @base_delay = base_delay
      @max_delay = max_delay
      @backoff_factor = backoff_factor
    end
  end

  # Information about a file to be uploaded
  class FileInfo
    attr_accessor :path, :name, :size, :mime_type, :relative_path

    def initialize(path:, name:, size:, mime_type:, relative_path:)
      @path = path
      @name = name
      @size = size
      @mime_type = mime_type
      @relative_path = relative_path
    end
  end
end