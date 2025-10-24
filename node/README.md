# TypeScript Contentful Asset Uploader

## Setup Instructions

1. Install dependencies:
   ```bash
   pnpm install
   pnpm --filter @contentful-uploaders/node install
   ```
2. Build the project:
   ```bash
   pnpm --filter @contentful-uploaders/node run build
   ```

## CLI Usage

Run the CLI with `ts-node` or the compiled output:

```bash
pnpm --filter @contentful-uploaders/node exec -- ts-node src/index.ts \
  --space $CONTENTFUL_SPACE_ID \
  --env $CONTENTFUL_ENV_ID \
  --token $CONTENTFUL_CMA_TOKEN \
  --dir ./assets \
  --concurrency 5 \
  --verbose
```

## Environment Variables

- `CONTENTFUL_SPACE_ID`
- `CONTENTFUL_ENV_ID`
- `CONTENTFUL_CMA_TOKEN`

## Example Output

```
Processed 3 files in 1543ms
Succeeded: 3, Failed: 0
```

## Troubleshooting

- Ensure the CMA token has upload permissions.
- Increase `--concurrency` carefully to avoid rate limiting.
- Use `--dry-run` to validate file discovery.

## Testing

```bash
pnpm --filter @contentful-uploaders/node test
```
