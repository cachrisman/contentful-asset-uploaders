<?php

declare(strict_types=1);

namespace ContentfulUploader;

class UploadStats
{
    private int $total = 0;
    private int $successful = 0;
    private int $failed = 0;
    private int $skipped = 0;
    private float $duration = 0.0;

    public function __construct(
        int $total = 0,
        int $successful = 0,
        int $failed = 0,
        int $skipped = 0,
        float $duration = 0.0
    ) {
        $this->total = $total;
        $this->successful = $successful;
        $this->failed = $failed;
        $this->skipped = $skipped;
        $this->duration = $duration;
    }

    public function getTotal(): int
    {
        return $this->total;
    }

    public function getSuccessful(): int
    {
        return $this->successful;
    }

    public function getFailed(): int
    {
        return $this->failed;
    }

    public function getSkipped(): int
    {
        return $this->skipped;
    }

    public function getDuration(): float
    {
        return $this->duration;
    }
}