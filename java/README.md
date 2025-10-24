# Java Contentful Asset Uploader

## Setup Instructions

```bash
./gradlew build
```

## CLI Usage

```bash
./gradlew run --args="--space $CONTENTFUL_SPACE_ID --env $CONTENTFUL_ENV_ID --token $CONTENTFUL_CMA_TOKEN --dir ./assets --concurrency 4 --verbose"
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

- Run `./gradlew dependencies` if dependencies fail to download.
- Use `--dry-run` to preview the workflow without uploading.
- Increase `--retries` when handling rate limits.

## Testing

```bash
./gradlew test
```
