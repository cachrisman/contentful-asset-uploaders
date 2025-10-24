<?php

declare(strict_types=1);

namespace ContentfulUploader\Command;

use ContentfulUploader\Uploader;
use ContentfulUploader\UploadOptions;
use Monolog\Handler\StreamHandler;
use Monolog\Logger;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Input\InputOption;
use Symfony\Component\Console\Output\OutputInterface;

class UploadCommand extends Command
{
    protected static $defaultName = 'upload';
    protected static $defaultDescription = 'Upload assets to Contentful';

    protected function configure(): void
    {
        $this
            ->addOption('space', 's', InputOption::VALUE_REQUIRED, 'Contentful Space ID')
            ->addOption('env', 'e', InputOption::VALUE_OPTIONAL, 'Contentful Environment ID', 'master')
            ->addOption('token', 't', InputOption::VALUE_REQUIRED, 'Contentful Management API Token')
            ->addOption('dir', 'd', InputOption::VALUE_OPTIONAL, 'Directory to upload files from')
            ->addOption('files', 'f', InputOption::VALUE_IS_ARRAY | InputOption::VALUE_OPTIONAL, 'Specific files to upload')
            ->addOption('concurrency', 'c', InputOption::VALUE_OPTIONAL, 'Number of concurrent uploads', 5)
            ->addOption('dry-run', null, InputOption::VALUE_NONE, 'Show what would be uploaded without actually uploading')
            ->addOption('verbose', 'v', InputOption::VALUE_NONE, 'Enable verbose output')
            ->addOption('json', null, InputOption::VALUE_NONE, 'Output results in JSON format')
            ->addOption('publish', null, InputOption::VALUE_NONE, 'Publish assets after upload')
            ->addOption('no-publish', null, InputOption::VALUE_NONE, 'Do not publish assets after upload');
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        // Check for environment variables if not provided via CLI
        $spaceId = $input->getOption('space') ?: $_ENV['CONTENTFUL_SPACE_ID'] ?? null;
        $environmentId = $input->getOption('env') ?: $_ENV['CONTENTFUL_ENV_ID'] ?? 'master';
        $accessToken = $input->getOption('token') ?: $_ENV['CONTENTFUL_CMA_TOKEN'] ?? null;

        if (!$spaceId || !$accessToken) {
            $output->writeln('<error>Error: Missing required parameters</error>');
            $output->writeln('<error>Please provide --space and --token, or set CONTENTFUL_SPACE_ID and CONTENTFUL_CMA_TOKEN environment variables</error>');
            return Command::FAILURE;
        }

        $directory = $input->getOption('dir');
        $files = $input->getOption('files');

        if (!$directory && empty($files)) {
            $output->writeln('<error>Error: Either --dir or --files must be specified</error>');
            return Command::FAILURE;
        }

        // Create logger
        $logger = new Logger('contentful-uploader');
        $logger->pushHandler(new StreamHandler('php://stdout', Logger::INFO));

        $options = new UploadOptions(
            spaceId: $spaceId,
            environmentId: $environmentId,
            accessToken: $accessToken,
            options: [
                'directory' => $directory,
                'files' => $files,
                'concurrency' => (int) $input->getOption('concurrency'),
                'dry_run' => $input->getOption('dry-run'),
                'verbose' => $input->getOption('verbose'),
                'json_output' => $input->getOption('json'),
                'publish' => $input->getOption('publish') && !$input->getOption('no-publish')
            ]
        );

        try {
            $uploader = new Uploader($options, $logger);
            $stats = $uploader->upload();

            return $stats->getFailed() > 0 ? Command::FAILURE : Command::SUCCESS;
        } catch (\Exception $error) {
            $output->writeln('<error>Upload failed: ' . $error->getMessage() . '</error>');
            return Command::FAILURE;
        }
    }
}