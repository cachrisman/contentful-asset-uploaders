<?php

declare(strict_types=1);

namespace ContentfulUploader\Utils;

use ContentfulUploader\RetryOptions;

class RetryUtils
{
    private RetryOptions $options;

    public function __construct(?RetryOptions $options = null)
    {
        $this->options = $options ?? new RetryOptions();
    }

    public function execute(callable $operation, string $context = 'operation'): mixed
    {
        $lastError = null;

        for ($attempt = 0; $attempt <= $this->options->getMaxRetries(); $attempt++) {
            try {
                return $operation();
            } catch (\Exception $error) {
                $lastError = $error;

                if ($attempt === $this->options->getMaxRetries()) {
                    throw $lastError;
                }

                if ($this->isRetryableError($error)) {
                    $delay = $this->calculateDelay($attempt);
                    echo sprintf(
                        "%s failed (attempt %d/%d): %s. Retrying in %.2fs...\n",
                        $context,
                        $attempt + 1,
                        $this->options->getMaxRetries() + 1,
                        $lastError->getMessage(),
                        $delay
                    );
                    usleep((int)($delay * 1000000));
                } else {
                    throw $lastError;
                }
            }
        }

        throw $lastError;
    }

    private function isRetryableError(\Exception $error): bool
    {
        $errorMessage = strtolower($error->getMessage());

        // Network errors
        if (str_contains($errorMessage, 'enotfound') || 
            str_contains($errorMessage, 'econnreset') || 
            str_contains($errorMessage, 'etimedout')) {
            return true;
        }

        // HTTP status codes that should be retried
        if (method_exists($error, 'getCode')) {
            $retryableStatuses = [408, 429, 500, 502, 503, 504];
            if (in_array($error->getCode(), $retryableStatuses, true)) {
                return true;
            }
        }

        // Rate limit errors
        if (str_contains($errorMessage, 'rate limit')) {
            return true;
        }

        return false;
    }

    private function calculateDelay(int $attempt): float
    {
        $delay = $this->options->getBaseDelay() * pow($this->options->getBackoffFactor(), $attempt);
        $delay = min($delay, $this->options->getMaxDelay());

        // Add jitter to prevent thundering herd
        $jitter = mt_rand(10, 30) / 100 * $delay;
        return $delay + $jitter;
    }
}