<?php

declare(strict_types=1);

namespace ContentfulUploader;

use Contentful\Management\Client;
use Contentful\Management\Resource\Asset;
use Contentful\Management\Resource\Upload;
use ContentfulUploader\Utils\FileUtils;
use ContentfulUploader\Utils\RetryUtils;
use Monolog\Logger;
use Symfony\Component\Filesystem\Filesystem;

class Uploader
{
    private UploadOptions $options;
    private RetryUtils $retryUtils;
    private Logger $logger;
    private Filesystem $filesystem;

    public function __construct(UploadOptions $options, Logger $logger)
    {
        $this->options = $options;
        $this->retryUtils = new RetryUtils();
        $this->logger = $logger;
        $this->filesystem = new Filesystem();
    }

    public function upload(): UploadStats
    {
        $startTime = microtime(true);
        $files = $this->discoverFiles();

        if (empty($files)) {
            $this->logger->info('No files found to upload.');
            return new UploadStats(
                total: 0,
                successful: 0,
                failed: 0,
                skipped: 0,
                duration: 0.0
            );
        }

        $this->logger->info(sprintf('Found %d files to upload.', count($files)));

        if ($this->options->isDryRun()) {
            $this->logger->info('Dry run mode - files that would be uploaded:');
            foreach ($files as $file) {
                $this->logger->info(sprintf(
                    '  - %s (%d bytes, %s)',
                    $file->getRelativePath(),
                    $file->getSize(),
                    $file->getMimeType()
                ));
            }
            return new UploadStats(
                total: count($files),
                successful: 0,
                failed: 0,
                skipped: count($files),
                duration: microtime(true) - $startTime
            );
        }

        // Upload files with concurrency control
        $results = $this->uploadFilesConcurrently($files);
        $stats = $this->calculateStats($results, microtime(true) - $startTime);
        $this->printResults($results, $stats);

        return $stats;
    }

    private function discoverFiles(): array
    {
        if (!empty($this->options->getFiles())) {
            $files = [];

            foreach ($this->options->getFiles() as $filePath) {
                if (FileUtils::validateFile($filePath)) {
                    $pathInfo = pathinfo($filePath);
                    $mimeType = FileUtils::getMimeType($filePath);

                    $files[] = new FileInfo(
                        path: $filePath,
                        name: $pathInfo['basename'],
                        size: filesize($filePath),
                        mimeType: $mimeType,
                        relativePath: $pathInfo['basename']
                    );
                } else {
                    $this->logger->warning(sprintf('File not found or invalid: %s', $filePath));
                }
            }

            return $files;
        }

        if ($this->options->getDirectory()) {
            return FileUtils::discoverFiles($this->options->getDirectory());
        }

        throw new \InvalidArgumentException('Either directory or files must be specified');
    }

    private function uploadFilesConcurrently(array $files): array
    {
        $results = [];
        $chunks = array_chunk($files, $this->options->getConcurrency());

        foreach ($chunks as $chunk) {
            $processes = [];

            foreach ($chunk as $file) {
                $processes[] = $this->uploadFile($file);
            }

            $results = array_merge($results, $processes);
        }

        return $results;
    }

    private function uploadFile(FileInfo $file): UploadResult
    {
        try {
            return $this->retryUtils->execute(
                fn() => $this->performUpload($file),
                "Upload {$file->getRelativePath()}"
            );
        } catch (\Exception $error) {
            $errorMessage = $error->getMessage();

            if ($this->options->isVerbose()) {
                $this->logger->error(sprintf('✗ Failed: %s - %s', $file->getRelativePath(), $errorMessage));
            }

            return new UploadResult(
                success: false,
                error: $errorMessage,
                file: $file->getPath(),
                size: $file->getSize(),
                status: UploadStatus::FAILED
            );
        }
    }

    private function performUpload(FileInfo $file): UploadResult
    {
        $client = new Client($this->options->getAccessToken());
        $space = $client->getSpace($this->options->getSpaceId());
        $environment = $space->getEnvironment($this->options->getEnvironmentId());

        // Read file content
        $fileContent = file_get_contents($file->getPath());

        // Create upload
        $upload = $environment->createUpload($fileContent);

        // Create asset
        $asset = $environment->createAsset(
            null,
            [
                'fields' => [
                    'title' => [
                        $this->options->getEnvironmentId() => $file->getName()
                    ],
                    'file' => [
                        $this->options->getEnvironmentId() => [
                            'fileName' => $file->getName(),
                            'contentType' => $file->getMimeType(),
                            'uploadFrom' => [
                                'sys' => [
                                    'type' => 'Link',
                                    'linkType' => 'Upload',
                                    'id' => $upload->getId()
                                ]
                            ]
                        ]
                    ]
                ]
            ]
        );

        // Process and publish asset
        $processedAsset = $asset->processForAllLocales();
        $publishedAsset = $this->options->isPublish() ? $processedAsset->publish() : $processedAsset;

        if ($this->options->isVerbose()) {
            $this->logger->info(sprintf('✓ Uploaded: %s -> %s', $file->getRelativePath(), $publishedAsset->getId()));
        }

        return new UploadResult(
            success: true,
            assetId: $publishedAsset->getId(),
            url: $publishedAsset->getFields()['file'][$this->options->getEnvironmentId()]['url'] ?? null,
            file: $file->getPath(),
            size: $file->getSize(),
            status: UploadStatus::SUCCESS
        );
    }

    private function calculateStats(array $results, float $duration): UploadStats
    {
        $successful = count(array_filter($results, fn($r) => $r->isSuccess()));
        $failed = count(array_filter($results, fn($r) => !$r->isSuccess()));
        $skipped = count(array_filter($results, fn($r) => $r->getStatus() === UploadStatus::SKIPPED));

        return new UploadStats(
            total: count($results),
            successful: $successful,
            failed: $failed,
            skipped: $skipped,
            duration: $duration
        );
    }

    private function printResults(array $results, UploadStats $stats): void
    {
        if ($this->options->isJsonOutput()) {
            $output = [
                'stats' => [
                    'total' => $stats->getTotal(),
                    'successful' => $stats->getSuccessful(),
                    'failed' => $stats->getFailed(),
                    'skipped' => $stats->getSkipped(),
                    'duration' => $stats->getDuration()
                ],
                'results' => array_map(fn($r) => [
                    'success' => $r->isSuccess(),
                    'asset_id' => $r->getAssetId(),
                    'url' => $r->getUrl(),
                    'file' => $r->getFile(),
                    'size' => $r->getSize(),
                    'error' => $r->getError()
                ], $results)
            ];
            echo json_encode($output, JSON_PRETTY_PRINT) . PHP_EOL;
            return;
        }

        echo "\n=== Upload Results ===" . PHP_EOL;
        echo "Total: {$stats->getTotal()}" . PHP_EOL;
        echo "Successful: {$stats->getSuccessful()}" . PHP_EOL;
        echo "Failed: {$stats->getFailed()}" . PHP_EOL;
        echo "Skipped: {$stats->getSkipped()}" . PHP_EOL;
        echo "Duration: " . number_format($stats->getDuration(), 2) . "s" . PHP_EOL;

        if ($stats->getFailed() > 0) {
            echo "\nFailed uploads:" . PHP_EOL;
            foreach ($results as $result) {
                if (!$result->isSuccess()) {
                    echo "  - {$result->getFile()}: {$result->getError()}" . PHP_EOL;
                }
            }
        }
    }
}