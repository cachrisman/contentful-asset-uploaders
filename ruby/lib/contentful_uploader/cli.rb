# frozen_string_literal: true

require "thor"
require "colorize"

module ContentfulUploader
  # Command-line interface for the Contentful uploader
  class CLI < Thor
    class_option :space, aliases: "-s", type: :string, required: true, desc: "Contentful Space ID"
    class_option :env, aliases: "-e", type: :string, default: "master", desc: "Contentful Environment ID"
    class_option :token, aliases: "-t", type: :string, required: true, desc: "Contentful Management API Token"
    class_option :concurrency, aliases: "-c", type: :numeric, default: 5, desc: "Number of concurrent uploads"
    class_option :verbose, aliases: "-v", type: :boolean, default: false, desc: "Enable verbose output"
    class_option :json, type: :boolean, default: false, desc: "Output results in JSON format"
    class_option :publish, type: :boolean, default: true, desc: "Publish assets after upload"

    desc "upload", "Upload assets to Contentful"
    option :dir, aliases: "-d", type: :string, desc: "Directory to upload files from"
    option :files, aliases: "-f", type: :array, desc: "Specific files to upload"
    option :"dry-run", type: :boolean, default: false, desc: "Show what would be uploaded without actually uploading"
    def upload
      # Check for environment variables if not provided via CLI
      space_id = options[:space] || ENV["CONTENTFUL_SPACE_ID"]
      environment_id = options[:env] || ENV["CONTENTFUL_ENV_ID"] || "master"
      access_token = options[:token] || ENV["CONTENTFUL_CMA_TOKEN"]

      unless space_id && access_token
        say "Error: Missing required parameters", :red
        say "Please provide --space and --token, or set CONTENTFUL_SPACE_ID and CONTENTFUL_CMA_TOKEN environment variables", :red
        exit 1
      end

      unless options[:dir] || (options[:files] && !options[:files].empty?)
        say "Error: Either --dir or --files must be specified", :red
        exit 1
      end

      upload_options = UploadOptions.new(
        space_id: space_id,
        environment_id: environment_id,
        access_token: access_token,
        directory: options[:dir],
        files: options[:files],
        concurrency: options[:concurrency],
        dry_run: options[:"dry-run"],
        verbose: options[:verbose],
        json_output: options[:json],
        publish: options[:publish]
      )

      begin
        uploader = Uploader.new(upload_options)
        stats = uploader.upload

        exit 1 if stats.failed > 0
      rescue StandardError => error
        say "Upload failed: #{error.message}", :red
        exit 1
      end
    end

    desc "version", "Show version information"
    def version
      say "Contentful Uploader v#{VERSION}"
    end

    default_task :upload

    def self.exit_on_failure?
      true
    end
  end
end