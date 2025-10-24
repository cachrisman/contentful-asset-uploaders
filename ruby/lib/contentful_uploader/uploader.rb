# frozen_string_literal: true

require "contentful-management"
require "concurrent"
require "json"
require "time"

module ContentfulUploader
  # Main uploader class for Contentful assets
  class Uploader
    def initialize(options)
      @options = options
      @retry_utils = Utils::RetryUtils.new
      @pool = Concurrent::FixedThreadPool.new(options.concurrency)
    end

    def upload
      start_time = Time.now
      files = discover_files

      if files.empty?
        puts "No files found to upload."
        return UploadStats.new(
          total: 0,
          successful: 0,
          failed: 0,
          skipped: 0,
          duration: 0.0
        )
      end

      puts "Found #{files.length} files to upload."

      if @options.dry_run
        puts "Dry run mode - files that would be uploaded:"
        files.each do |file|
          puts "  - #{file.relative_path} (#{file.size} bytes, #{file.mime_type})"
        end
        return UploadStats.new(
          total: files.length,
          successful: 0,
          failed: 0,
          skipped: files.length,
          duration: Time.now - start_time
        )
      end

      # Upload files concurrently
      futures = files.map do |file|
        Concurrent::Future.execute(executor: @pool) do
          upload_file(file)
        end
      end

      results = futures.map(&:value!)
      stats = calculate_stats(results, Time.now - start_time)
      print_results(results, stats)

      stats
    ensure
      @pool.shutdown
      @pool.wait_for_termination(30)
    end

    private

    def discover_files
      if @options.files && !@options.files.empty?
        files = []

        @options.files.each do |file_path|
          if Utils::FileUtils.validate_file(file_path)
            path = Pathname.new(file_path)
            mime_type = MIME::Types.type_for(file_path).first&.content_type || "application/octet-stream"

            files << FileInfo.new(
              path: file_path,
              name: path.basename.to_s,
              size: path.size,
              mime_type: mime_type,
              relative_path: path.basename.to_s
            )
          else
            puts "Warning: File not found or invalid: #{file_path}"
          end
        end

        files
      elsif @options.directory
        Utils::FileUtils.discover_files(@options.directory)
      else
        raise ArgumentError, "Either directory or files must be specified"
      end
    end

    def upload_file(file)
      @retry_utils.execute(
        -> { perform_upload(file) },
        "Upload #{file.relative_path}"
      )
    rescue StandardError => error
      error_message = error.message

      puts "✗ Failed: #{file.relative_path} - #{error_message}" if @options.verbose

      UploadResult.new(
        success: false,
        error: error_message,
        file: file.path,
        size: file.size,
        status: :failed
      )
    end

    def perform_upload(file)
      client = Contentful::Management::Client.new(@options.access_token)
      space = client.spaces.find(@options.space_id)
      environment = space.environments.find(@options.environment_id)

      # Read file content
      file_content = File.binread(file.path)

      # Create upload
      upload = environment.uploads.create(file_content)

      # Create asset
      asset = environment.assets.create(
        nil,
        {
          "fields" => {
            "title" => {
              @options.environment_id => file.name
            },
            "file" => {
              @options.environment_id => {
                "fileName" => file.name,
                "contentType" => file.mime_type,
                "uploadFrom" => {
                  "sys" => {
                    "type" => "Link",
                    "linkType" => "Upload",
                    "id" => upload.id
                  }
                }
              }
            }
          }
        }
      )

      # Process and publish asset
      processed_asset = asset.process_for_all_locales
      published_asset = @options.publish ? processed_asset.publish : processed_asset

      puts "✓ Uploaded: #{file.relative_path} -> #{published_asset.id}" if @options.verbose

      UploadResult.new(
        success: true,
        asset_id: published_asset.id,
        url: published_asset.fields["file"][@options.environment_id]["url"],
        file: file.path,
        size: file.size,
        status: :success
      )
    end

    def calculate_stats(results, duration)
      successful = results.count(&:success)
      failed = results.count { |r| !r.success }
      skipped = results.count { |r| r.status == :skipped }

      UploadStats.new(
        total: results.length,
        successful: successful,
        failed: failed,
        skipped: skipped,
        duration: duration
      )
    end

    def print_results(results, stats)
      if @options.json_output
        output = {
          "stats" => {
            "total" => stats.total,
            "successful" => stats.successful,
            "failed" => stats.failed,
            "skipped" => stats.skipped,
            "duration" => stats.duration
          },
          "results" => results.map do |r|
            {
              "success" => r.success,
              "asset_id" => r.asset_id,
              "url" => r.url,
              "file" => r.file,
              "size" => r.size,
              "error" => r.error
            }
          end
        }
        puts JSON.pretty_generate(output)
        return
      end

      puts "\n=== Upload Results ==="
      puts "Total: #{stats.total}"
      puts "Successful: #{stats.successful}"
      puts "Failed: #{stats.failed}"
      puts "Skipped: #{stats.skipped}"
      puts "Duration: #{stats.duration.round(2)}s"

      if stats.failed > 0
        puts "\nFailed uploads:"
        results.select { |r| !r.success }.each do |r|
          puts "  - #{r.file}: #{r.error}"
        end
      end
    end
  end
end