# frozen_string_literal: true

require "spec_helper"

RSpec.describe ContentfulUploader::Utils::RetryUtils do
  let(:retry_options) do
    ContentfulUploader::RetryOptions.new(
      max_retries: 2,
      base_delay: 0.01,
      max_delay: 0.1,
      backoff_factor: 2
    )
  end

  let(:retry_utils) { described_class.new(retry_options) }

  describe "#execute" do
    it "executes operation successfully on first try" do
      operation = double("operation")
      allow(operation).to receive(:call).and_return("success")

      result = retry_utils.execute(operation)

      expect(result).to eq("success")
      expect(operation).to have_received(:call).once
    end

    it "retries on retryable errors" do
      operation = double("operation")
      allow(operation).to receive(:call).and_return(
        StandardError.new("Rate limit exceeded"),
        StandardError.new("Network error"),
        "success"
      )

      result = retry_utils.execute(operation)

      expect(result).to eq("success")
      expect(operation).to have_received(:call).exactly(3).times
    end

    it "fails after max retries" do
      operation = double("operation")
      allow(operation).to receive(:call).and_raise(StandardError.new("Rate limit exceeded"))

      expect { retry_utils.execute(operation) }.to raise_error(StandardError, "Rate limit exceeded")
      expect(operation).to have_received(:call).exactly(3).times # 1 initial + 2 retries
    end

    it "does not retry on non-retryable errors" do
      operation = double("operation")
      allow(operation).to receive(:call).and_raise(StandardError.new("Validation error"))

      expect { retry_utils.execute(operation) }.to raise_error(StandardError, "Validation error")
      expect(operation).to have_received(:call).once
    end
  end

  describe "#retryable_error?" do
    it "identifies retryable errors correctly" do
      # Network errors
      expect(retry_utils.send(:retryable_error?, StandardError.new("ENOTFOUND error"))).to be true
      expect(retry_utils.send(:retryable_error?, StandardError.new("ECONNRESET error"))).to be true
      expect(retry_utils.send(:retryable_error?, StandardError.new("ETIMEDOUT error"))).to be true

      # Rate limit errors
      expect(retry_utils.send(:retryable_error?, StandardError.new("Rate limit exceeded"))).to be true
      expect(retry_utils.send(:retryable_error?, StandardError.new("rate limit error"))).to be true

      # HTTP status codes
      error_429 = StandardError.new("HTTP 429")
      allow(error_429).to receive(:status_code).and_return(429)
      expect(retry_utils.send(:retryable_error?, error_429)).to be true

      error_500 = StandardError.new("HTTP 500")
      allow(error_500).to receive(:status_code).and_return(500)
      expect(retry_utils.send(:retryable_error?, error_500)).to be true

      # Non-retryable errors
      expect(retry_utils.send(:retryable_error?, StandardError.new("Validation error"))).to be false
      expect(retry_utils.send(:retryable_error?, StandardError.new("Permission denied"))).to be false
    end
  end

  describe "#calculate_delay" do
    it "calculates delay with exponential backoff" do
      # First attempt should have base delay
      delay1 = retry_utils.send(:calculate_delay, 0)
      expect(delay1).to be >= retry_options.base_delay

      # Second attempt should have increased delay
      delay2 = retry_utils.send(:calculate_delay, 1)
      expect(delay2).to be > delay1

      # Delay should not exceed max delay
      delay3 = retry_utils.send(:calculate_delay, 10)
      expect(delay3).to be <= retry_options.max_delay
    end
  end
end