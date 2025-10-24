# Contentful Uploader - Node.js/TypeScript

A TypeScript/Node.js CLI tool for uploading and publishing assets to Contentful spaces.

## Features

- Upload individual files or entire directories
- Concurrent uploads with configurable concurrency
- Automatic retry and re-queue of failed uploads
- Automatic publish after successful upload
- Dry-run mode for testing
- Verbose logging and JSON output
- Support for all file types

## Installation

```bash
npm install
npm run build
```

## Usage

### CLI

```bash
# Upload a directory
npx contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets

# Upload specific files
npx contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --files ./image1.jpg ./image2.png

# Dry run to see what would be uploaded
npx contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets --dry-run

# Verbose output with custom concurrency
npx contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets --verbose --concurrency 10

# JSON output for scripting
npx contentful-upload --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets --json
```

### Environment Variables

You can set these environment variables instead of using CLI flags:

- `CONTENTFUL_SPACE_ID`: Your Contentful Space ID
- `CONTENTFUL_ENV_ID`: Your Contentful Environment ID (defaults to 'master')
- `CONTENTFUL_CMA_TOKEN`: Your Contentful Management API Token

### Programmatic Usage

```typescript
import { ContentfulUploader } from '@contentful-uploaders/node';

const uploader = new ContentfulUploader({
  spaceId: 'your-space-id',
  environmentId: 'master',
  accessToken: 'your-token',
  directory: './assets',
  concurrency: 5,
  publish: true,
});

const stats = await uploader.upload();
console.log(`Uploaded ${stats.successful} files successfully`);
```

## CLI Options

| Option | Alias | Type | Description | Default |
|--------|-------|------|-------------|---------|
| `--space` | `-s` | string | Contentful Space ID | Required |
| `--env` | `-e` | string | Contentful Environment ID | 'master' |
| `--token` | `-t` | string | Contentful Management API Token | Required |
| `--dir` | `-d` | string | Directory to upload files from | - |
| `--files` | `-f` | array | Specific files to upload | - |
| `--concurrency` | `-c` | number | Number of concurrent uploads | 5 |
| `--dry-run` | - | boolean | Show what would be uploaded | false |
| `--verbose` | `-v` | boolean | Enable verbose output | false |
| `--json` | - | boolean | Output results in JSON format | false |
| `--publish` | - | boolean | Publish assets after upload | true |

## Development

```bash
# Install dependencies
npm install

# Build the project
npm run build

# Run in development mode
npm run dev

# Run tests
npm test

# Run tests with coverage
npm run test:coverage

# Lint code
npm run lint

# Format code
npm run format
```

## Error Handling

The uploader includes robust error handling:

- **Retry Logic**: Automatically retries failed uploads with exponential backoff
- **Rate Limiting**: Respects Contentful's rate limits
- **Network Errors**: Handles transient network issues
- **Validation**: Validates files before upload

## Examples

### Upload Images from a Directory

```bash
npx contentful-upload \
  --space abc123 \
  --token cma-token-xyz \
  --dir ./images \
  --verbose
```

### Upload Specific Files with High Concurrency

```bash
npx contentful-upload \
  --space abc123 \
  --token cma-token-xyz \
  --files ./hero.jpg ./logo.png ./banner.svg \
  --concurrency 10
```

### Dry Run to Preview Uploads

```bash
npx contentful-upload \
  --space abc123 \
  --token cma-token-xyz \
  --dir ./assets \
  --dry-run \
  --verbose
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
npx contentful-upload --space abc123 --token xyz --dir ./assets --verbose
```

### JSON Output

For programmatic processing, use `--json` to get structured output:

```bash
npx contentful-upload --space abc123 --token xyz --dir ./assets --json > results.json
```