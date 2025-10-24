<?php

declare(strict_types=1);

namespace Contentful\Uploader;

use Contentful\Management\Client;
use Symfony\Component\Console\Output\OutputInterface;

class Uploader
{
    public function __construct(private readonly Config $config)
    {
    }

    /**
     * @return array<string, mixed>
     */
    public function run(OutputInterface $output): array
    {
        $files = $this->discoverFiles();
        if (count($files) === 0) {
            throw new \RuntimeException('No files found to upload');
        }

        $results = [];
        if ($this->config->dryRun) {
            foreach ($files as $file) {
                $output->writeln(sprintf('[dry-run] Would upload %s', $file));
                $results[] = ['file' => $file, 'assetId' => null, 'published' => false];
            }
        } else {
            if (!class_exists(Client::class)) {
                throw new \RuntimeException('contentful/management package is required for live uploads');
            }
            $client = new Client($this->config->token);
            $environment = $client->environments->find($this->config->space, $this->config->environment);
            foreach ($files as $file) {
                $results[] = $this->uploadFile($environment, $file, $output);
            }
        }

        $succeeded = count(array_filter($results, static fn ($r) => !isset($r['error'])));
        $summary = [
            'results' => $results,
            'total' => count($results),
            'succeeded' => $succeeded,
            'failed' => count($results) - $succeeded,
        ];

        return $summary;
    }

    /**
     * @return string[]
     */
    private function discoverFiles(): array
    {
        $files = [];
        foreach ($this->config->files as $file) {
            $files[] = realpath($file) ?: $file;
        }
        if ($this->config->directory !== null) {
            $iterator = new \RecursiveIteratorIterator(new \RecursiveDirectoryIterator($this->config->directory));
            /** @var \SplFileInfo $fileInfo */
            foreach ($iterator as $fileInfo) {
                if ($fileInfo->isDir()) {
                    continue;
                }
                if (str_starts_with($fileInfo->getFilename(), '.')) {
                    continue;
                }
                if ($this->isHidden($fileInfo->getPath())) {
                    continue;
                }
                $files[] = $fileInfo->getRealPath() ?: $fileInfo->getPathname();
            }
        }
        $files = array_values(array_unique($files));
        sort($files);
        return $files;
    }

    /**
     * @return array<string, mixed>
     */
    private function uploadFile($environment, string $file, OutputInterface $output): array
    {
        $callback = function () use ($environment, $file) {
            $upload = $environment->getUploads()->createFromFile($file);
            $assets = $environment->getAssets();
            $asset = $assets->create(null, [
                'fields' => [
                    'title' => ['en-US' => basename($file)],
                    'file' => [
                        'en-US' => [
                            'fileName' => basename($file),
                            'contentType' => $this->guessContentType($file),
                            'uploadFrom' => [
                                'sys' => [
                                    'type' => 'Link',
                                    'linkType' => 'Upload',
                                    'id' => $upload->getId(),
                                ],
                            ],
                        ],
                    ],
                ],
            ]);
            $asset->process();
            $asset->publish();

            return ['file' => $file, 'assetId' => $asset->getId(), 'published' => true];
        };

        try {
            return $this->withRetry($callback);
        } catch (\Throwable $exception) {
            return ['file' => $file, 'assetId' => null, 'published' => false, 'error' => $exception->getMessage()];
        }
    }

    /**
     * @template T
     * @param callable():T $callback
     * @return T
     */
    private function withRetry(callable $callback)
    {
        $attempt = 0;
        while (true) {
            try {
                return $callback();
            } catch (\Throwable $exception) {
                $attempt++;
                if ($attempt > $this->config->retries) {
                    throw $exception;
                }
                $delay = min(0.5 * (2 ** ($attempt - 1)), 30);
                usleep((int) ($delay * 1_000_000));
            }
        }
    }

    private function guessContentType(string $file): string
    {
        return match (strtolower(pathinfo($file, PATHINFO_EXTENSION))) {
            'png' => 'image/png',
            'jpg', 'jpeg' => 'image/jpeg',
            'gif' => 'image/gif',
            'svg' => 'image/svg+xml',
            'mp4' => 'video/mp4',
            'pdf' => 'application/pdf',
            default => 'application/octet-stream',
        };
    }

    private function isHidden(string $path): bool
    {
        $parts = explode(DIRECTORY_SEPARATOR, $path);
        foreach ($parts as $part) {
            if (str_starts_with($part, '.') && strlen($part) > 1) {
                return true;
            }
        }
        return false;
    }
}
