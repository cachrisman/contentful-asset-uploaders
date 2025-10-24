# C# Contentful Asset Uploader

## Setup Instructions

```bash
dotnet restore
```

## CLI Usage

```bash
dotnet run --project src/ContentfulUploader -- \
  --space $CONTENTFUL_SPACE_ID \
  --env $CONTENTFUL_ENV_ID \
  --token $CONTENTFUL_CMA_TOKEN \
  --dir ./assets \
  --concurrency 4 \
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

- Ensure .NET 8 SDK is installed.
- Use `--dry-run` to inspect file discovery.
- Increase `--retries` if you see rate-limit failures.

## Testing

```bash
dotnet test tests/ContentfulUploader.Tests
```
