package com.contentful.uploader.util;

import java.util.Random;
import java.util.concurrent.Callable;
import java.util.function.Supplier;

public class RetryUtils {
    private final int maxRetries;
    private final long baseDelayMs;
    private final long maxDelayMs;
    private final double backoffFactor;
    private final Random random = new Random();

    public RetryUtils() {
        this(3, 1000, 30000, 2.0);
    }

    public RetryUtils(int maxRetries, long baseDelayMs, long maxDelayMs, double backoffFactor) {
        this.maxRetries = maxRetries;
        this.baseDelayMs = baseDelayMs;
        this.maxDelayMs = maxDelayMs;
        this.backoffFactor = backoffFactor;
    }

    public <T> T execute(Callable<T> operation, String context) throws Exception {
        Exception lastError = null;

        for (int attempt = 0; attempt <= maxRetries; attempt++) {
            try {
                return operation.call();
            } catch (Exception error) {
                lastError = error;

                if (attempt == maxRetries) {
                    throw lastError;
                }

                if (isRetryableError(error)) {
                    long delay = calculateDelay(attempt);
                    System.out.printf("%s failed (attempt %d/%d): %s. Retrying in %.2fs...%n",
                            context, attempt + 1, maxRetries + 1, lastError.getMessage(), delay / 1000.0);
                    Thread.sleep(delay);
                } else {
                    throw lastError;
                }
            }
        }

        throw lastError;
    }

    private boolean isRetryableError(Exception error) {
        String errorMessage = error.getMessage().toLowerCase();

        // Network errors
        if (errorMessage.contains("enotfound") || 
            errorMessage.contains("econnreset") || 
            errorMessage.contains("etimedout")) {
            return true;
        }

        // HTTP status codes that should be retried
        if (error instanceof java.net.HttpRetryException) {
            int responseCode = ((java.net.HttpRetryException) error).responseCode();
            int[] retryableStatuses = {408, 429, 500, 502, 503, 504};
            for (int status : retryableStatuses) {
                if (status == responseCode) {
                    return true;
                }
            }
        }

        // Rate limit errors
        if (errorMessage.contains("rate limit")) {
            return true;
        }

        return false;
    }

    private long calculateDelay(int attempt) {
        long delay = (long) (baseDelayMs * Math.pow(backoffFactor, attempt));
        delay = Math.min(delay, maxDelayMs);

        // Add jitter to prevent thundering herd
        long jitter = (long) (random.nextDouble() * 0.3 * delay);
        return delay + jitter;
    }
}