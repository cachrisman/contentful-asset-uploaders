<?php

declare(strict_types=1);

namespace ContentfulUploader\Tests;

use ContentfulUploader\FileInfo;
use ContentfulUploader\Uploader;
use ContentfulUploader\UploadOptions;
use ContentfulUploader\UploadStatus;
use Monolog\Logger;
use Monolog\Handler\NullHandler;
use PHPUnit\Framework\TestCase;

class UploaderTest extends TestCase
{
    private UploadOptions $options;
    private Logger $logger;

    protected function setUp(): void
    {
        $this->options = new UploadOptions(
            spaceId: 'test-space',
            environmentId: 'master',
            accessToken: 'test-token',
            options: [
                'directory' => '/test/dir',
                'concurrency' => 2,
                'dry_run' => false,
                'verbose' => false,
                'json_output' => false,
                'publish' => true
            ]
        );

        $this->logger = new Logger('test');
        $this->logger->pushHandler(new NullHandler());
    }

    public function testUploadWithDryRun(): void
    {
        $dryRunOptions = new UploadOptions(
            spaceId: 'test-space',
            environmentId: 'master',
            accessToken: 'test-token',
            options: ['dry_run' => true, 'directory' => '/test/dir']
        );

        $uploader = new Uploader($dryRunOptions, $this->logger);
        
        // Mock the discoverFiles method
        $reflection = new \ReflectionClass($uploader);
        $discoverFilesMethod = $reflection->getMethod('discoverFiles');
        $discoverFilesMethod->setAccessible(true);
        
        $mockFiles = [
            new FileInfo(
                path: '/test/dir/file1.jpg',
                name: 'file1.jpg',
                size: 1024,
                mimeType: 'image/jpeg',
                relativePath: 'file1.jpg'
            )
        ];

        $discoverFilesMethod->invoke($uploader);
        
        // This would normally be called by upload(), but we're testing the dry run logic
        $stats = $uploader->upload();
        
        $this->assertEquals(0, $stats->getSuccessful());
        $this->assertEquals(0, $stats->getFailed());
        $this->assertGreaterThan(0, $stats->getSkipped());
    }

    public function testCalculateStats(): void
    {
        $uploader = new Uploader($this->options, $this->logger);
        
        $results = [
            new \ContentfulUploader\UploadResult(
                success: true,
                file: 'file1.jpg',
                size: 1024,
                status: UploadStatus::SUCCESS
            ),
            new \ContentfulUploader\UploadResult(
                success: true,
                file: 'file2.jpg',
                size: 2048,
                status: UploadStatus::SUCCESS
            ),
            new \ContentfulUploader\UploadResult(
                success: false,
                file: 'file3.jpg',
                size: 512,
                status: UploadStatus::FAILED
            )
        ];

        $reflection = new \ReflectionClass($uploader);
        $calculateStatsMethod = $reflection->getMethod('calculateStats');
        $calculateStatsMethod->setAccessible(true);

        $stats = $calculateStatsMethod->invoke($uploader, $results, 1.5);

        $this->assertEquals(3, $stats->getTotal());
        $this->assertEquals(2, $stats->getSuccessful());
        $this->assertEquals(1, $stats->getFailed());
        $this->assertEquals(0, $stats->getSkipped());
        $this->assertEquals(1.5, $stats->getDuration());
    }
}