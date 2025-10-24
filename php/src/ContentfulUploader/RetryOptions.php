<?php

declare(strict_types=1);

namespace ContentfulUploader;

class RetryOptions
{
    private int $maxRetries = 3;
    private float $baseDelay = 1.0;
    private float $maxDelay = 30.0;
    private float $backoffFactor = 2.0;

    public function __construct(
        int $maxRetries = 3,
        float $baseDelay = 1.0,
        float $maxDelay = 30.0,
        float $backoffFactor = 2.0
    ) {
        $this->maxRetries = $maxRetries;
        $this->baseDelay = $baseDelay;
        $this->maxDelay = $maxDelay;
        $this->backoffFactor = $backoffFactor;
    }

    public function getMaxRetries(): int
    {
        return $this->maxRetries;
    }

    public function getBaseDelay(): float
    {
        return $this->baseDelay;
    }

    public function getMaxDelay(): float
    {
        return $this->maxDelay;
    }

    public function getBackoffFactor(): float
    {
        return $this->backoffFactor;
    }
}