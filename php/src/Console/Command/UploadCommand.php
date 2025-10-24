<?php

declare(strict_types=1);

namespace Contentful\Uploader\Console\Command;

use Contentful\Uploader\Config;
use Contentful\Uploader\Uploader;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Input\InputOption;
use Symfony\Component\Console\Output\OutputInterface;

class UploadCommand extends Command
{
    protected static $defaultName = 'upload';

    protected function configure(): void
    {
        $this
            ->setDescription('Upload assets to Contentful')
            ->addOption('space', null, InputOption::VALUE_REQUIRED, 'Contentful space ID', getenv('CONTENTFUL_SPACE_ID') ?: null)
            ->addOption('env', null, InputOption::VALUE_REQUIRED, 'Environment ID', getenv('CONTENTFUL_ENV_ID') ?: null)
            ->addOption('token', null, InputOption::VALUE_REQUIRED, 'CMA token', getenv('CONTENTFUL_CMA_TOKEN') ?: null)
            ->addOption('dir', null, InputOption::VALUE_OPTIONAL, 'Directory of files to upload')
            ->addOption('files', null, InputOption::VALUE_OPTIONAL, 'Comma-separated list of files to upload')
            ->addOption('concurrency', null, InputOption::VALUE_OPTIONAL, 'Maximum concurrent uploads', '5')
            ->addOption('dry-run', null, InputOption::VALUE_NONE, 'Simulate uploads without hitting Contentful')
            ->addOption('verbose', null, InputOption::VALUE_NONE, 'Enable verbose logging')
            ->addOption('json', null, InputOption::VALUE_NONE, 'Emit JSON output')
            ->addOption('retries', null, InputOption::VALUE_OPTIONAL, 'Retry attempts', '3');
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        $config = Config::fromInput($input);
        $uploader = new Uploader($config);
        $summary = $uploader->run($output);

        if ($config->json) {
            $output->writeln(json_encode($summary, JSON_PRETTY_PRINT));
        } else {
            $output->writeln(sprintf('Processed %d files', $summary['total']));
            $output->writeln(sprintf('Succeeded: %d, Failed: %d', $summary['succeeded'], $summary['failed']));
        }

        return $summary['failed'] > 0 ? Command::FAILURE : Command::SUCCESS;
    }
}
