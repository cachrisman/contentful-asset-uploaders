# Contentful Uploader - Ruby

A Ruby CLI tool for uploading and publishing assets to Contentful spaces.

## Features

- Upload individual files or entire directories
- Concurrent uploads with configurable concurrency
- Automatic retry and re-queue of failed uploads
- Automatic publish after successful upload
- Dry-run mode for testing
- Verbose logging and JSON output
- Support for all file types
- Thread-safe concurrent processing

## Installation

```bash
# Install from source
gem install contentful-uploader

# Or add to your Gemfile
gem 'contentful-uploader'
```

## Usage

### CLI

```bash
# Upload a directory
contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets

# Upload specific files
contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --files ./image1.jpg ./image2.png

# Dry run to see what would be uploaded
contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets --dry-run

# Verbose output with custom concurrency
contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets --verbose --concurrency 10

# JSON output for scripting
contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets --json
```

### Environment Variables

You can set these environment variables instead of using CLI flags:

- `CONTENTFUL_SPACE_ID`: Your Contentful Space ID
- `CONTENTFUL_ENV_ID`: Your Contentful Environment ID (defaults to 'master')
- `CONTENTFUL_CMA_TOKEN`: Your Contentful Management API Token

### Programmatic Usage

```ruby
require 'contentful_uploader'

uploader = ContentfulUploader::Uploader.new(
  ContentfulUploader::UploadOptions.new(
    space_id: 'your-space-id',
    environment_id: 'master',
    access_token: 'your-token',
    directory: './assets',
    concurrency: 5,
    publish: true
  )
)

stats = uploader.upload
puts "Uploaded #{stats.successful} files successfully"
```

## CLI Options

| Option | Short | Type | Description | Default |
|--------|-------|------|-------------|---------|
| `--space` | `-s` | string | Contentful Space ID | Required |
| `--env` | `-e` | string | Contentful Environment ID | 'master' |
| `--token` | `-t` | string | Contentful Management API Token | Required |
| `--dir` | `-d` | string | Directory to upload files from | - |
| `--files` | `-f` | array | Specific files to upload | - |
| `--concurrency` | `-c` | number | Number of concurrent uploads | 5 |
| `--dry-run` | - | flag | Show what would be uploaded | false |
| `--verbose` | `-v` | flag | Enable verbose output | false |
| `--json` | - | flag | Output results in JSON format | false |
| `--publish` | - | flag | Publish assets after upload | true |

## Development

```bash
# Install dependencies
bundle install

# Run tests
bundle exec rspec

# Run tests with coverage
bundle exec rspec --format documentation

# Lint code
bundle exec rubocop

# Format code
bundle exec rubocop -a

# Build gem
bundle exec gem build contentful_uploader.gemspec

# Install locally
bundle exec gem install contentful_uploader-1.0.0.gem
```

## Error Handling

The uploader includes robust error handling:

- **Retry Logic**: Automatically retries failed uploads with exponential backoff
- **Rate Limiting**: Respects Contentful's rate limits
- **Network Errors**: Handles transient network issues
- **Validation**: Validates files before upload
- **Thread Safety**: Uses thread pools for concurrent processing

## Examples

### Upload Images from a Directory

```bash
contentful-upload \
  --space abc123 \
  --token cma-token-xyz \
  --dir ./images \
  --verbose
```

### Upload Specific Files with High Concurrency

```bash
contentful-upload \
  --space abc123 \
  --token cma-token-xyz \
  --files ./hero.jpg ./logo.png ./banner.svg \
  --concurrency 10
```

### Dry Run to Preview Uploads

```bash
contentful-upload \
  --space abc123 \
  --token cma-token-xyz \
  --dir ./assets \
  --dry-run \
  --verbose
```

### Ruby Script Usage

```ruby
require 'contentful_uploader'

# Configure uploader
options = ContentfulUploader::UploadOptions.new(
  space_id: ENV['CONTENTFUL_SPACE_ID'],
  environment_id: 'master',
  access_token: ENV['CONTENTFUL_CMA_TOKEN'],
  directory: './assets',
  concurrency: 10,
  verbose: true
)

# Create and run uploader
uploader = ContentfulUploader::Uploader.new(options)
stats = uploader.upload

puts "Upload complete: #{stats.successful}/#{stats.total} files uploaded"
puts "Duration: #{stats.duration.round(2)}s"

if stats.failed > 0
  puts "Failed uploads: #{stats.failed}"
  exit 1
end
```

## Troubleshooting

### Common Issues

1. **Authentication Error**: Make sure your CMA token has the correct permissions
2. **Space Not Found**: Verify your Space ID is correct
3. **File Not Found**: Check that the file paths are correct and files exist
4. **Rate Limiting**: Reduce concurrency or add delays between requests
5. **Thread Pool Issues**: Ensure proper cleanup of thread pools

### Debug Mode

Use `--verbose` to see detailed information about each upload:

```bash
contentful-upload --space abc123 --token xyz --dir ./assets --verbose
```

### JSON Output

For programmatic processing, use `--json` to get structured output:

```bash
contentful-upload --space abc123 --token xyz --dir ./assets --json > results.json
```

## Requirements

- Ruby 2.7+
- Contentful Management API access
- Valid Contentful Space ID and Management API Token

## Thread Safety

The uploader uses `concurrent-ruby` for thread-safe concurrent processing. Each upload operation runs in its own thread within a fixed thread pool, ensuring safe concurrent access to shared resources.