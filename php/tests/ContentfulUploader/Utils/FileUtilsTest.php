<?php

declare(strict_types=1);

namespace ContentfulUploader\Tests\Utils;

use ContentfulUploader\Utils\FileUtils;
use PHPUnit\Framework\TestCase;

class FileUtilsTest extends TestCase
{
    public function testValidateFile(): void
    {
        $tempFile = tempnam(sys_get_temp_dir(), 'test');
        file_put_contents($tempFile, 'test content');

        $this->assertTrue(FileUtils::validateFile($tempFile));
        $this->assertFalse(FileUtils::validateFile('/nonexistent/file.txt'));

        unlink($tempFile);
    }

    public function testGetFileExtension(): void
    {
        $this->assertEquals('jpg', FileUtils::getFileExtension('test.jpg'));
        $this->assertEquals('png', FileUtils::getFileExtension('test.PNG'));
        $this->assertEquals('', FileUtils::getFileExtension('test'));
        $this->assertEquals('gz', FileUtils::getFileExtension('test.tar.gz'));
    }

    public function testIsImageFile(): void
    {
        $this->assertTrue(FileUtils::isImageFile('test.jpg'));
        $this->assertTrue(FileUtils::isImageFile('test.jpeg'));
        $this->assertTrue(FileUtils::isImageFile('test.png'));
        $this->assertTrue(FileUtils::isImageFile('test.gif'));
        $this->assertTrue(FileUtils::isImageFile('test.webp'));
        $this->assertTrue(FileUtils::isImageFile('test.svg'));
        $this->assertFalse(FileUtils::isImageFile('test.txt'));
        $this->assertFalse(FileUtils::isImageFile('test.mp4'));
    }

    public function testIsVideoFile(): void
    {
        $this->assertTrue(FileUtils::isVideoFile('test.mp4'));
        $this->assertTrue(FileUtils::isVideoFile('test.avi'));
        $this->assertTrue(FileUtils::isVideoFile('test.mov'));
        $this->assertTrue(FileUtils::isVideoFile('test.wmv'));
        $this->assertTrue(FileUtils::isVideoFile('test.flv'));
        $this->assertTrue(FileUtils::isVideoFile('test.webm'));
        $this->assertTrue(FileUtils::isVideoFile('test.mkv'));
        $this->assertFalse(FileUtils::isVideoFile('test.txt'));
        $this->assertFalse(FileUtils::isVideoFile('test.jpg'));
    }

    public function testIsAudioFile(): void
    {
        $this->assertTrue(FileUtils::isAudioFile('test.mp3'));
        $this->assertTrue(FileUtils::isAudioFile('test.wav'));
        $this->assertTrue(FileUtils::isAudioFile('test.flac'));
        $this->assertTrue(FileUtils::isAudioFile('test.aac'));
        $this->assertTrue(FileUtils::isAudioFile('test.ogg'));
        $this->assertTrue(FileUtils::isAudioFile('test.m4a'));
        $this->assertFalse(FileUtils::isAudioFile('test.txt'));
        $this->assertFalse(FileUtils::isAudioFile('test.jpg'));
    }

    public function testDiscoverFiles(): void
    {
        $tempDir = sys_get_temp_dir() . '/contentful_test_' . uniqid();
        mkdir($tempDir, 0755, true);

        // Create test files
        file_put_contents($tempDir . '/file1.jpg', 'fake image data');
        file_put_contents($tempDir . '/file2.png', 'fake image data');
        mkdir($tempDir . '/subdir', 0755, true);
        file_put_contents($tempDir . '/subdir/file3.txt', 'fake text data');

        $files = FileUtils::discoverFiles($tempDir);

        $this->assertCount(3, $files);
        $fileNames = array_map(fn($f) => $f->getName(), $files);
        $this->assertContains('file1.jpg', $fileNames);
        $this->assertContains('file2.png', $fileNames);
        $this->assertContains('file3.txt', $fileNames);

        // Test pattern filtering
        $filteredFiles = FileUtils::discoverFiles($tempDir, ['*.jpg', '*.png']);
        $this->assertCount(2, $filteredFiles);

        // Cleanup
        $this->removeDirectory($tempDir);
    }

    private function removeDirectory(string $dir): void
    {
        if (is_dir($dir)) {
            $files = array_diff(scandir($dir), ['.', '..']);
            foreach ($files as $file) {
                $path = $dir . '/' . $file;
                is_dir($path) ? $this->removeDirectory($path) : unlink($path);
            }
            rmdir($dir);
        }
    }
}