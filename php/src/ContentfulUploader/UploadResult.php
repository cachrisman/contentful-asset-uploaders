<?php

declare(strict_types=1);

namespace ContentfulUploader;

class UploadResult
{
    private bool $success;
    private ?string $assetId = null;
    private ?string $url = null;
    private ?string $error = null;
    private string $file = '';
    private int $size = 0;
    private UploadStatus $status = UploadStatus::FAILED;

    public function __construct(
        bool $success,
        ?string $assetId = null,
        ?string $url = null,
        ?string $error = null,
        string $file = '',
        int $size = 0,
        UploadStatus $status = UploadStatus::FAILED
    ) {
        $this->success = $success;
        $this->assetId = $assetId;
        $this->url = $url;
        $this->error = $error;
        $this->file = $file;
        $this->size = $size;
        $this->status = $status;
    }

    public function isSuccess(): bool
    {
        return $this->success;
    }

    public function getAssetId(): ?string
    {
        return $this->assetId;
    }

    public function getUrl(): ?string
    {
        return $this->url;
    }

    public function getError(): ?string
    {
        return $this->error;
    }

    public function getFile(): string
    {
        return $this->file;
    }

    public function getSize(): int
    {
        return $this->size;
    }

    public function getStatus(): UploadStatus
    {
        return $this->status;
    }
}