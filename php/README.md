# Contentful Uploader - PHP

A PHP CLI tool for uploading and publishing assets to Contentful spaces.

## Features

- Upload individual files or entire directories
- Concurrent uploads with configurable concurrency
- Automatic retry and re-queue of failed uploads
- Automatic publish after successful upload
- Dry-run mode for testing
- Verbose logging and JSON output
- Support for all file types
- Modern PHP 7.4+ with strict typing

## Installation

```bash
# Install dependencies
composer install

# Install globally (optional)
composer global require contentful-uploaders/php
```

## Usage

### CLI

```bash
# Upload a directory
php bin/contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets

# Upload specific files
php bin/contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --files ./image1.jpg ./image2.png

# Dry run to see what would be uploaded
php bin/contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets --dry-run

# Verbose output with custom concurrency
php bin/contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets --verbose --concurrency 10

# JSON output for scripting
php bin/contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets --json
```

### Environment Variables

You can set these environment variables instead of using CLI flags:

- `CONTENTFUL_SPACE_ID`: Your Contentful Space ID
- `CONTENTFUL_ENV_ID`: Your Contentful Environment ID (defaults to 'master')
- `CONTENTFUL_CMA_TOKEN`: Your Contentful Management API Token

### Programmatic Usage

```php
<?php

use ContentfulUploader\Uploader;
use ContentfulUploader\UploadOptions;
use Monolog\Logger;
use Monolog\Handler\StreamHandler;

$logger = new Logger('contentful-uploader');
$logger->pushHandler(new StreamHandler('php://stdout', Logger::INFO));

$options = new UploadOptions(
    spaceId: 'your-space-id',
    environmentId: 'master',
    accessToken: 'your-token',
    options: [
        'directory' => './assets',
        'concurrency' => 5,
        'publish' => true
    ]
);

$uploader = new Uploader($options, $logger);
$stats = $uploader->upload();

echo "Uploaded {$stats->getSuccessful()} files successfully\n";
```

## CLI Options

| Option | Short | Type | Description | Default |
|--------|-------|------|-------------|---------|
| `--space` | `-s` | string | Contentful Space ID | Required |
| `--env` | `-e` | string | Contentful Environment ID | 'master' |
| `--token` | `-t` | string | Contentful Management API Token | Required |
| `--dir` | `-d` | string | Directory to upload files from | - |
| `--files` | `-f` | array | Specific files to upload | - |
| `--concurrency` | `-c` | int | Number of concurrent uploads | 5 |
| `--dry-run` | - | flag | Show what would be uploaded | false |
| `--verbose` | `-v` | flag | Enable verbose output | false |
| `--json` | - | flag | Output results in JSON format | false |
| `--publish` | - | flag | Publish assets after upload | true |
| `--no-publish` | - | flag | Do not publish assets after upload | false |

## Development

```bash
# Install dependencies
composer install

# Run tests
composer test

# Run tests with coverage
composer test-coverage

# Lint code
composer cs-check

# Fix code style
composer cs-fix

# Static analysis
composer stan

# Run all quality checks
composer quality
```

## Error Handling

The uploader includes robust error handling:

- **Retry Logic**: Automatically retries failed uploads with exponential backoff
- **Rate Limiting**: Respects Contentful's rate limits
- **Network Errors**: Handles transient network issues
- **Validation**: Validates files before upload
- **Logging**: Comprehensive logging with Monolog

## Examples

### Upload Images from a Directory

```bash
php bin/contentful-upload \
  --space abc123 \
  --token cma-token-xyz \
  --dir ./images \
  --verbose
```

### Upload Specific Files with High Concurrency

```bash
php bin/contentful-upload \
  --space abc123 \
  --token cma-token-xyz \
  --files ./hero.jpg ./logo.png ./banner.svg \
  --concurrency 10
```

### Dry Run to Preview Uploads

```bash
php bin/contentful-upload \
  --space abc123 \
  --token cma-token-xyz \
  --dir ./assets \
  --dry-run \
  --verbose
```

### PHP Script Usage

```php
<?php

require_once 'vendor/autoload.php';

use ContentfulUploader\Uploader;
use ContentfulUploader\UploadOptions;
use Monolog\Logger;
use Monolog\Handler\StreamHandler;

// Configure logger
$logger = new Logger('contentful-uploader');
$logger->pushHandler(new StreamHandler('php://stdout', Logger::INFO));

// Configure uploader
$options = new UploadOptions(
    spaceId: $_ENV['CONTENTFUL_SPACE_ID'],
    environmentId: 'master',
    accessToken: $_ENV['CONTENTFUL_CMA_TOKEN'],
    options: [
        'directory' => './assets',
        'concurrency' => 10,
        'verbose' => true
    ]
);

// Create and run uploader
$uploader = new Uploader($options, $logger);
$stats = $uploader->upload();

echo "Upload complete: {$stats->getSuccessful()}/{$stats->getTotal()} files uploaded\n";
echo "Duration: " . number_format($stats->getDuration(), 2) . "s\n";

if ($stats->getFailed() > 0) {
    echo "Failed uploads: {$stats->getFailed()}\n";
    exit(1);
}
```

## Troubleshooting

### Common Issues

1. **Authentication Error**: Make sure your CMA token has the correct permissions
2. **Space Not Found**: Verify your Space ID is correct
3. **File Not Found**: Check that the file paths are correct and files exist
4. **Rate Limiting**: Reduce concurrency or add delays between requests
5. **Memory Issues**: Increase PHP memory limit for large files

### Debug Mode

Use `--verbose` to see detailed information about each upload:

```bash
php bin/contentful-upload --space abc123 --token xyz --dir ./assets --verbose
```

### JSON Output

For programmatic processing, use `--json` to get structured output:

```bash
php bin/contentful-upload --space abc123 --token xyz --dir ./assets --json > results.json
```

## Requirements

- PHP 7.4+
- Contentful Management API access
- Valid Contentful Space ID and Management API Token
- Composer for dependency management

## Architecture

The PHP implementation uses:

- **Symfony Console**: For CLI interface
- **Contentful Management SDK**: For API interactions
- **Monolog**: For logging
- **PHPUnit**: For testing
- **PHPStan**: For static analysis
- **PHP CS Fixer**: For code formatting