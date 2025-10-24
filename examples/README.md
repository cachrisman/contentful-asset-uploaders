# Contentful Uploaders Examples

This directory contains example scripts demonstrating how to use the Contentful Uploaders CLI tools.

## Available Examples

### 1. Upload Directory (`upload-directory.sh`)
Upload all files from a directory to Contentful with verbose output.

```bash
chmod +x examples/upload-directory.sh
./examples/upload-directory.sh
```

**Use case**: Batch upload all assets from a folder structure.

### 2. Upload Specific Files (`upload-specific-files.sh`)
Upload individual files with custom concurrency settings.

```bash
chmod +x examples/upload-specific-files.sh
./examples/upload-specific-files.sh
```

**Use case**: Upload only specific files that have been updated or created.

### 3. Dry Run (`dry-run-example.sh`)
Preview what would be uploaded without actually uploading.

```bash
chmod +x examples/dry-run-example.sh
./examples/dry-run-example.sh
```

**Use case**: Test your upload configuration before committing to actual uploads.

### 4. JSON Output (`json-output-example.sh`)
Upload with machine-readable JSON output for automation.

```bash
chmod +x examples/json-output-example.sh
./examples/json-output-example.sh
```

**Use case**: Integrate uploads into CI/CD pipelines or automation scripts.

## Before Running Examples

1. Copy `env.example` to `.env` and fill in your Contentful credentials:
   ```bash
   cp env.example .env
   # Edit .env with your actual credentials
   ```

2. Source the environment variables:
   ```bash
   source .env
   ```

3. Choose your preferred language implementation and uncomment the relevant line in each example script.

## Language-Specific Usage

### TypeScript/Node.js
```bash
cd ts
npm install
npm run build
npm run dev -- --dir ./assets --verbose
```

### Python
```bash
cd python
pip install -e .
contentful-upload --dir ./assets --verbose
```

### Ruby
```bash
cd ruby
bundle install
bundle exec exe/contentful-upload --dir ./assets --verbose
```

### PHP
```bash
cd php
composer install
php bin/contentful-upload --dir ./assets --verbose
```

### C#
```bash
cd csharp
dotnet restore
dotnet run -- --directory ./assets --verbose
```

### Java
```bash
cd java
mvn clean install
java -jar target/contentful-uploader-1.0.0.jar --directory ./assets --verbose
```

## Common Options

All implementations support these options:

| Option | Description | Example |
|--------|-------------|---------|
| `--space` / `-s` | Contentful Space ID | `--space abc123` |
| `--env` / `-e` | Environment ID | `--env master` |
| `--token` / `-t` | CMA Token | `--token xyz...` |
| `--dir` / `-d` | Upload directory | `--dir ./assets` |
| `--files` / `-f` | Specific files | `--files file1.jpg file2.png` |
| `--concurrency` / `-c` | Concurrent uploads | `--concurrency 10` |
| `--dry-run` | Preview mode | `--dry-run` |
| `--verbose` / `-v` | Detailed output | `--verbose` |
| `--json` | JSON output | `--json` |
| `--publish` | Publish after upload | `--publish` (default: true) |

## Advanced Examples

### Upload with High Concurrency
```bash
contentful-upload --dir ./assets --concurrency 20 --verbose
```

### Upload Without Publishing
```bash
contentful-upload --dir ./assets --no-publish
```

### Upload and Save Results to File
```bash
contentful-upload --dir ./assets --json > results.json
```

### Upload Specific File Types
```bash
# Upload only images
find ./assets -type f \( -name "*.jpg" -o -name "*.png" \) | \
  xargs contentful-upload --files
```

## Troubleshooting

### Authentication Errors
- Verify your CMA token has the correct permissions
- Check that your Space ID is correct
- Ensure the token hasn't expired

### File Not Found Errors
- Verify file paths are correct
- Check file permissions
- Ensure files aren't empty (0 bytes)

### Rate Limiting
- Reduce concurrency: `--concurrency 3`
- The tool automatically retries with exponential backoff
- Consider uploading in smaller batches

### Memory Issues
- Reduce concurrency
- Upload in smaller batches
- Increase system memory limits if needed

## Integration Examples

### GitHub Actions
See `.github/workflows/ci.yml` for CI/CD integration examples.

### NPM Scripts
```json
{
  "scripts": {
    "upload:dev": "contentful-upload --space $DEV_SPACE_ID --dir ./assets",
    "upload:prod": "contentful-upload --space $PROD_SPACE_ID --dir ./assets"
  }
}
```

### Makefile
```makefile
upload-assets:
	cd ts && npm run dev -- --dir ../assets --verbose

upload-prod:
	cd ts && npm run dev -- --space $(PROD_SPACE_ID) --dir ../assets
```

## Support

For more information:
- See individual language README files in each directory
- Check the main [README.md](../README.md)
- Read the [Architecture Documentation](../docs/architecture.md)
- File an issue on [GitHub](https://github.com/cachrisman/contentful-asset-uploaders/issues)

