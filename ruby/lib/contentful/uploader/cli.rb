# frozen_string_literal: true

require 'thor'
require_relative 'service'

module Contentful
  module Uploader
    class CLI < Thor
      class_option :space, type: :string, aliases: '--space', desc: 'Contentful space ID', required: true, banner: 'ID'
      class_option :env, type: :string, aliases: '--env', desc: 'Contentful environment ID', required: true, banner: 'ID'
      class_option :token, type: :string, aliases: '--token', desc: 'Contentful CMA token', required: true, banner: 'TOKEN'
      class_option :dir, type: :string, desc: 'Directory containing files to upload'
      class_option :files, type: :string, desc: 'Comma-separated list of files to upload'
      class_option :concurrency, type: :numeric, default: 5, desc: 'Maximum concurrent uploads'
      class_option :dry_run, type: :boolean, default: false, desc: 'Simulate uploads without network calls'
      class_option :verbose, type: :boolean, default: false, desc: 'Enable verbose output'
      class_option :json, type: :boolean, default: false, desc: 'Emit JSON output'
      class_option :retries, type: :numeric, default: 3, desc: 'Retry attempts for transient failures'

      desc 'upload', 'Upload assets to Contentful'
      def upload
        config = Service::Config.from_options(options)
        service = Service.new(config)
        summary = service.run
        if config.json?
          puts summary.to_json
        else
          puts "Processed #{summary.total} files"
          puts "Succeeded: #{summary.succeeded}, Failed: #{summary.failed}"
        end
        exit(1) if summary.failed.positive?
      rescue Service::ConfigurationError => e
        warn e.message
        exit(1)
      end

      default_task :upload
    end
  end
end
