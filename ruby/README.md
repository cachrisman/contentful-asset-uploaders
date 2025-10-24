# Ruby Contentful Asset Uploader

## Setup Instructions

```bash
bundle install
```

## CLI Usage

```bash
bundle exec contentful-uploader \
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
Processed 2 files
Succeeded: 2, Failed: 0
```

## Troubleshooting

- Install dependencies via `bundle install`.
- Use `--dry-run` to verify discovery.
- Increase `--retries` if you encounter rate limits.

## Testing

```bash
bundle exec rspec
```
