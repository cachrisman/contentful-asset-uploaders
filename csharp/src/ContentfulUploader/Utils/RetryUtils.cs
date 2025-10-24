using System;
using System.Threading;
using System.Threading.Tasks;

namespace ContentfulUploader.Utils;

public class RetryUtils
{
    private readonly int _maxRetries;
    private readonly TimeSpan _baseDelay;
    private readonly TimeSpan _maxDelay;
    private readonly double _backoffFactor;

    public RetryUtils(int maxRetries = 3, TimeSpan? baseDelay = null, TimeSpan? maxDelay = null, double backoffFactor = 2.0)
    {
        _maxRetries = maxRetries;
        _baseDelay = baseDelay ?? TimeSpan.FromSeconds(1);
        _maxDelay = maxDelay ?? TimeSpan.FromSeconds(30);
        _backoffFactor = backoffFactor;
    }

    public async Task<T> ExecuteAsync<T>(Func<Task<T>> operation, string context = "operation")
    {
        Exception? lastError = null;

        for (int attempt = 0; attempt <= _maxRetries; attempt++)
        {
            try
            {
                return await operation();
            }
            catch (Exception error)
            {
                lastError = error;

                if (attempt == _maxRetries)
                {
                    throw lastError;
                }

                if (IsRetryableError(error))
                {
                    var delay = CalculateDelay(attempt);
                    Console.WriteLine($"{context} failed (attempt {attempt + 1}/{_maxRetries + 1}): {lastError.Message}. Retrying in {delay.TotalSeconds:F2}s...");
                    await Task.Delay(delay);
                }
                else
                {
                    throw lastError;
                }
            }
        }

        throw lastError!;
    }

    private bool IsRetryableError(Exception error)
    {
        var errorMessage = error.Message.ToLowerInvariant();

        // Network errors
        if (errorMessage.Contains("enotfound") || 
            errorMessage.Contains("econnreset") || 
            errorMessage.Contains("etimedout"))
        {
            return true;
        }

        // HTTP status codes that should be retried
        if (error is HttpRequestException httpError)
        {
            // Check if it's a retryable HTTP status code
            var retryableStatuses = new[] { 408, 429, 500, 502, 503, 504 };
            // Note: HttpRequestException doesn't directly expose status code
            // This would need to be enhanced based on the actual HTTP client used
        }

        // Rate limit errors
        if (errorMessage.Contains("rate limit"))
        {
            return true;
        }

        return false;
    }

    private TimeSpan CalculateDelay(int attempt)
    {
        var delay = TimeSpan.FromMilliseconds(_baseDelay.TotalMilliseconds * Math.Pow(_backoffFactor, attempt));
        delay = TimeSpan.FromMilliseconds(Math.Min(delay.TotalMilliseconds, _maxDelay.TotalMilliseconds));

        // Add jitter to prevent thundering herd
        var jitter = TimeSpan.FromMilliseconds(Random.Shared.Next(10, 30) / 100.0 * delay.TotalMilliseconds);
        return delay.Add(jitter);
    }
}