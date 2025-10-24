# Contentful Uploader - Python

A Python CLI tool for uploading and publishing assets to Contentful spaces.

## Features

- Upload individual files or entire directories
- Concurrent uploads with configurable concurrency
- Automatic retry and re-queue of failed uploads
- Automatic publish after successful upload
- Dry-run mode for testing
- Verbose logging and JSON output
- Support for all file types
- Async/await support for high performance

## Installation

```bash
# Install from source
pip install -e .

# Install with development dependencies
pip install -e ".[dev]"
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

```python
import asyncio
from contentful_uploader import ContentfulUploader, UploadOptions

async def main():
    uploader = ContentfulUploader(UploadOptions(
        space_id='your-space-id',
        environment_id='master',
        access_token='your-token',
        directory='./assets',
        concurrency=5,
        publish=True
    ))
    
    stats = await uploader.upload()
    print(f"Uploaded {stats.successful} files successfully")

asyncio.run(main())
```

## CLI Options

| Option | Short | Type | Description | Default |
|--------|-------|------|-------------|---------|
| `--space` | `-s` | string | Contentful Space ID | Required |
| `--env` | `-e` | string | Contentful Environment ID | 'master' |
| `--token` | `-t` | string | Contentful Management API Token | Required |
| `--dir` | `-d` | string | Directory to upload files from | - |
| `--files` | `-f` | string | Specific files to upload (can be used multiple times) | - |
| `--concurrency` | `-c` | int | Number of concurrent uploads | 5 |
| `--dry-run` | - | flag | Show what would be uploaded | false |
| `--verbose` | `-v` | flag | Enable verbose output | false |
| `--json` | - | flag | Output results in JSON format | false |
| `--publish/--no-publish` | - | flag | Publish assets after upload | true |

## Development

```bash
# Install dependencies
pip install -e ".[dev]"

# Run tests
pytest

# Run tests with coverage
pytest --cov=contentful_uploader --cov-report=html

# Format code
black contentful_uploader/
isort contentful_uploader/

# Lint code
flake8 contentful_uploader/

# Type checking
mypy contentful_uploader/
```

## Error Handling

The uploader includes robust error handling:

- **Retry Logic**: Automatically retries failed uploads with exponential backoff
- **Rate Limiting**: Respects Contentful's rate limits with throttling
- **Network Errors**: Handles transient network issues
- **Validation**: Validates files before upload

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

### Async Usage in Python Script

```python
import asyncio
from contentful_uploader import ContentfulUploader, UploadOptions

async def upload_assets():
    options = UploadOptions(
        space_id='your-space-id',
        environment_id='master',
        access_token='your-token',
        directory='./assets',
        concurrency=10,
        verbose=True
    )
    
    uploader = ContentfulUploader(options)
    stats = await uploader.upload()
    
    print(f"Upload complete: {stats.successful}/{stats.total} files uploaded")
    return stats

# Run the async function
stats = asyncio.run(upload_assets())
```

## Troubleshooting

### Common Issues

1. **Authentication Error**: Make sure your CMA token has the correct permissions
2. **Space Not Found**: Verify your Space ID is correct
3. **File Not Found**: Check that the file paths are correct and files exist
4. **Rate Limiting**: Reduce concurrency or add delays between requests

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

- Python 3.8+
- Contentful Management API access
- Valid Contentful Space ID and Management API Token