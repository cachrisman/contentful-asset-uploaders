<?php

declare(strict_types=1);

namespace ContentfulUploader;

class UploadOptions
{
    private string $spaceId;
    private string $environmentId;
    private string $accessToken;
    private ?string $directory = null;
    private array $files = [];
    private int $concurrency = 5;
    private bool $dryRun = false;
    private bool $verbose = false;
    private bool $jsonOutput = false;
    private bool $publish = true;

    public function __construct(
        string $spaceId,
        string $environmentId,
        string $accessToken,
        array $options = []
    ) {
        $this->spaceId = $spaceId;
        $this->environmentId = $environmentId;
        $this->accessToken = $accessToken;
        
        $this->directory = $options['directory'] ?? null;
        $this->files = $options['files'] ?? [];
        $this->concurrency = $options['concurrency'] ?? 5;
        $this->dryRun = $options['dry_run'] ?? false;
        $this->verbose = $options['verbose'] ?? false;
        $this->jsonOutput = $options['json_output'] ?? false;
        $this->publish = $options['publish'] ?? true;
    }

    public function getSpaceId(): string
    {
        return $this->spaceId;
    }

    public function getEnvironmentId(): string
    {
        return $this->environmentId;
    }

    public function getAccessToken(): string
    {
        return $this->accessToken;
    }

    public function getDirectory(): ?string
    {
        return $this->directory;
    }

    public function getFiles(): array
    {
        return $this->files;
    }

    public function getConcurrency(): int
    {
        return $this->concurrency;
    }

    public function isDryRun(): bool
    {
        return $this->dryRun;
    }

    public function isVerbose(): bool
    {
        return $this->verbose;
    }

    public function isJsonOutput(): bool
    {
        return $this->jsonOutput;
    }

    public function isPublish(): bool
    {
        return $this->publish;
    }
}