# frozen_string_literal: true

require 'json'
require 'fileutils'
require 'set'
require 'thread'
begin
  require 'contentful/management'
rescue LoadError
  warn 'contentful-management gem is not installed. Install it to enable uploads.'
end

module Contentful
  module Uploader
    class Service
      class ConfigurationError < StandardError; end

      Summary = Struct.new(:results, :total, :succeeded, :failed, keyword_init: true) do
        def to_json(*_args)
          {
            results: results,
            total: total,
            succeeded: succeeded,
            failed: failed
          }.to_json
        end
      end

      class Config
        attr_reader :space, :env, :token, :dir, :files, :concurrency, :dry_run, :verbose, :json, :retries

        def self.from_options(opts)
          files = opts[:files]&.split(',')&.map(&:strip)&.reject(&:empty?) || []
          new(
            space: opts[:space] || ENV['CONTENTFUL_SPACE_ID'],
            env: opts[:env] || ENV['CONTENTFUL_ENV_ID'],
            token: opts[:token] || ENV['CONTENTFUL_CMA_TOKEN'],
            dir: opts[:dir],
            files: files,
            concurrency: (opts[:concurrency] || 5).to_i,
            dry_run: opts[:dry_run],
            verbose: opts[:verbose],
            json: opts[:json],
            retries: (opts[:retries] || 3).to_i
          )
        end

        def initialize(space:, env:, token:, dir:, files:, concurrency:, dry_run:, verbose:, json:, retries:)
          @space = space
          @env = env
          @token = token
          @dir = dir
          @files = files
          @concurrency = concurrency
          @dry_run = dry_run
          @verbose = verbose
          @json = json
          @retries = retries
        end

        def json?
          @json
        end
      end

      def initialize(config)
        @config = config
        validate!
      end

      def run
        files = discover_files
        raise ConfigurationError, 'No files found to upload' if files.empty?

        results = []
        mutex = Mutex.new
        queue = Queue.new
        files.each { |file| queue << file }

        if config.dry_run
            files.each do |file|
              log "[dry-run] Would upload #{file}"
              mutex.synchronize { results << { file: file, assetId: nil, published: false } }
            end
            return build_summary(results)
          end

        client = Contentful::Management::Client.new(config.token)
        environment = client.environments(config.space).find(config.env)

        workers = Array.new(config.concurrency) do
          Thread.new do
            until queue.empty?
              file = begin
                queue.pop(true)
              rescue ThreadError
                nil
              end
              next unless file

              begin
                result = with_retry { upload_file(environment, file) }
                log "Uploaded #{file}"
                mutex.synchronize { results << result }
              rescue StandardError => e
                warn "Failed to upload #{file}: #{e.message}"
                mutex.synchronize do
                  results << { file: file, assetId: nil, published: false, error: e.message }
                end
              end
            end
          end
        end

        workers.each(&:join)
        build_summary(results)
      end

      private

      attr_reader :config

      def validate!
        raise ConfigurationError, 'Missing space ID' unless config.space
        raise ConfigurationError, 'Missing environment ID' unless config.env
        raise ConfigurationError, 'Missing token' unless config.token
        raise ConfigurationError, 'Provide either --dir or --files' if config.dir.nil? && config.files.empty?
      end

      def discover_files
        files = Set.new(config.files.map { |f| File.expand_path(f) })
        return files.to_a unless config.dir

        Dir.glob(File.join(config.dir, '**', '*')).each do |path|
          next if File.directory?(path)
          next if File.basename(path).start_with?('.')
          next if File.basename(File.dirname(path)).start_with?('.')

          files << File.expand_path(path)
        end
        files.to_a.sort
      end

      def upload_file(environment, file)
        upload = environment.uploads.create(File.new(file))
        asset = environment.assets.create(
          nil,
          fields: {
            title: { 'en-US' => File.basename(file) },
            file: {
              'en-US' => {
                fileName: File.basename(file),
                contentType: content_type(file),
                uploadFrom: { 'sys' => { 'type' => 'Link', 'linkType' => 'Upload', 'id' => upload.id } }
              }
            }
          }
        )
        asset.process_file('en-US')
        asset.publish
        { file: file, assetId: asset.id, published: true }
      end

      def content_type(file)
        case File.extname(file).downcase
        when '.png' then 'image/png'
        when '.jpg', '.jpeg' then 'image/jpeg'
        when '.gif' then 'image/gif'
        when '.svg' then 'image/svg+xml'
        when '.mp4' then 'video/mp4'
        when '.pdf' then 'application/pdf'
        else 'application/octet-stream'
        end
      end

      def with_retry
        attempts = 0
        begin
          return yield
        rescue StandardError => e
          attempts += 1
          raise if attempts > config.retries

          sleep([0.5 * (2**(attempts - 1)), 30].min)
          retry
        end
      end

      def log(message)
        puts(message) if config.verbose
      end

      def build_summary(results)
        total = results.length
        succeeded = results.count { |r| r[:error].nil? }
        failed = total - succeeded
        Summary.new(results: results, total: total, succeeded: succeeded, failed: failed)
      end
    end
  end
end
