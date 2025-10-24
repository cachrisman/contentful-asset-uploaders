<?php

declare(strict_types=1);

namespace ContentfulUploader;

class FileInfo
{
    private string $path;
    private string $name;
    private int $size;
    private string $mimeType;
    private string $relativePath;

    public function __construct(
        string $path,
        string $name,
        int $size,
        string $mimeType,
        string $relativePath
    ) {
        $this->path = $path;
        $this->name = $name;
        $this->size = $size;
        $this->mimeType = $mimeType;
        $this->relativePath = $relativePath;
    }

    public function getPath(): string
    {
        return $this->path;
    }

    public function getName(): string
    {
        return $this->name;
    }

    public function getSize(): int
    {
        return $this->size;
    }

    public function getMimeType(): string
    {
        return $this->mimeType;
    }

    public function getRelativePath(): string
    {
        return $this->relativePath;
    }
}