<?php

declare(strict_types=1);

namespace ContentfulUploader\Utils;

use ContentfulUploader\FileInfo;

class FileUtils
{
    public static function discoverFiles(string $directory, ?array $patterns = null): array
    {
        $files = [];
        
        if (!is_dir($directory)) {
            return $files;
        }

        $iterator = new \RecursiveIteratorIterator(
            new \RecursiveDirectoryIterator($directory, \RecursiveDirectoryIterator::SKIP_DOTS)
        );

        foreach ($iterator as $file) {
            if ($file->isFile()) {
                $relativePath = str_replace($directory . DIRECTORY_SEPARATOR, '', $file->getPathname());
                
                // Apply pattern filtering if provided
                if ($patterns && !self::matchesPatterns($file->getPathname(), $patterns)) {
                    continue;
                }

                $mimeType = self::getMimeType($file->getPathname());

                $files[] = new FileInfo(
                    path: $file->getPathname(),
                    name: $file->getFilename(),
                    size: $file->getSize(),
                    mimeType: $mimeType,
                    relativePath: $relativePath
                );
            }
        }

        return $files;
    }

    public static function validateFile(string $filePath): bool
    {
        return file_exists($filePath) && is_file($filePath) && filesize($filePath) > 0;
    }

    public static function getMimeType(string $filePath): string
    {
        $finfo = finfo_open(FILEINFO_MIME_TYPE);
        $mimeType = finfo_file($finfo, $filePath);
        finfo_close($finfo);

        return $mimeType ?: 'application/octet-stream';
    }

    public static function getFileExtension(string $filePath): string
    {
        return strtolower(pathinfo($filePath, PATHINFO_EXTENSION));
    }

    public static function isImageFile(string $filePath): bool
    {
        $imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp', 'svg', 'bmp', 'tiff'];
        return in_array(self::getFileExtension($filePath), $imageExtensions, true);
    }

    public static function isVideoFile(string $filePath): bool
    {
        $videoExtensions = ['mp4', 'avi', 'mov', 'wmv', 'flv', 'webm', 'mkv'];
        return in_array(self::getFileExtension($filePath), $videoExtensions, true);
    }

    public static function isAudioFile(string $filePath): bool
    {
        $audioExtensions = ['mp3', 'wav', 'flac', 'aac', 'ogg', 'm4a'];
        return in_array(self::getFileExtension($filePath), $audioExtensions, true);
    }

    private static function matchesPatterns(string $filePath, array $patterns): bool
    {
        foreach ($patterns as $pattern) {
            if (str_contains($filePath, $pattern) || str_contains(basename($filePath), $pattern)) {
                return true;
            }
        }
        return false;
    }
}