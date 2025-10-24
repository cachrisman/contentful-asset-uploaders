# PHP Contentful Asset Uploader

## Setup Instructions

```bash
composer install
```

## CLI Usage

```bash
php bin/contentful-uploader \
  --space=$CONTENTFUL_SPACE_ID \
  --env=$CONTENTFUL_ENV_ID \
  --token=$CONTENTFUL_CMA_TOKEN \
  --dir=./assets \
  --concurrency=4 \
  --verbose
```

## Environment Variables

- `CONTENTFUL_SPACE_ID`
- `CONTENTFUL_ENV_ID`
- `CONTENTFUL_CMA_TOKEN`

## Example Output

```
Processed 3 files
Succeeded: 3, Failed: 0
```

## Troubleshooting

- Ensure Composer dependencies are installed.
- Use `--dry-run` to verify discovery without uploading.
- Increase `--retries` for rate limit resilience.

## Testing

```bash
composer test
```
