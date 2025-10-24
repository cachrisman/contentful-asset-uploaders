# frozen_string_literal: true

module ContentfulUploader
  module Utils
    # Manages retry logic with exponential backoff
    class RetryUtils
      def initialize(options = RetryOptions.new)
        @options = options
      end

      def execute(operation, context = "operation")
        last_error = nil

        (0..@options.max_retries).each do |attempt|
          begin
            return operation.call
          rescue StandardError => error
            last_error = error

            if attempt == @options.max_retries
              raise last_error
            end

            if retryable_error?(error)
              delay = calculate_delay(attempt)
              puts "#{context} failed (attempt #{attempt + 1}/#{@options.max_retries + 1}): #{last_error}. Retrying in #{delay.round(2)}s..."
              sleep(delay)
            else
              raise last_error
            end
          end
        end

        raise last_error
      end

      private

      def retryable_error?(error)
        error_message = error.message.downcase

        # Network errors
        return true if %w[enotfound econnreset etimedout].any? { |code| error_message.include?(code) }

        # HTTP status codes that should be retried
        if error.respond_to?(:status_code)
          retryable_statuses = [408, 429, 500, 502, 503, 504]
          return retryable_statuses.include?(error.status_code)
        end

        # Rate limit errors
        return true if error_message.include?("rate limit")

        false
      end

      def calculate_delay(attempt)
        delay = @options.base_delay * (@options.backoff_factor**attempt)
        delay = [delay, @options.max_delay].min

        # Add jitter to prevent thundering herd
        jitter = rand(0.1..0.3) * delay
        delay + jitter
      end
    end
  end
end