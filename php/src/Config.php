<?php

declare(strict_types=1);

namespace Contentful\Uploader;

use Symfony\Component\Console\Input\InputInterface;

class Config
{
    public function __construct(
        public readonly string $space,
        public readonly string $environment,
        public readonly string $token,
        public readonly ?string $directory,
        /** @var string[] */
        public readonly array $files,
        public readonly int $concurrency,
        public readonly bool $dryRun,
        public readonly bool $verbose,
        public readonly bool $json,
        public readonly int $retries
    ) {
    }

    /** @return self */
    public static function fromInput(InputInterface $input): self
    {
        $space = (string) $input->getOption('space');
        $env = (string) $input->getOption('env');
        $token = (string) $input->getOption('token');
        $dir = $input->getOption('dir');
        $filesOption = (string) ($input->getOption('files') ?? '');
        $files = array_filter(array_map('trim', explode(',', $filesOption)));

        if ($space === '' || $env === '' || $token === '') {
            throw new \InvalidArgumentException('Missing required configuration values');
        }
        if ($dir === null && count($files) === 0) {
            throw new \InvalidArgumentException('Provide either --dir or --files');
        }

        return new self(
            $space,
            $env,
            $token,
            $dir ? (string) $dir : null,
            $files,
            (int) $input->getOption('concurrency'),
            (bool) $input->getOption('dry-run'),
            (bool) $input->getOption('verbose'),
            (bool) $input->getOption('json'),
            (int) $input->getOption('retries')
        );
    }
}
