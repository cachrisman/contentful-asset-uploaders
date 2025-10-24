# Python Contentful Asset Uploader

## Setup Instructions

```bash
python -m venv .venv
source .venv/bin/activate
pip install -e .[dev]
```

## CLI Usage

```bash
python -m contentful_uploader.cli \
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

- Ensure dependencies are installed with `pip install -e .[dev]`.
- Use `--dry-run` to verify file discovery without uploading.
- Increase retries with `--retries` if you frequently hit rate limits.

## Testing

```bash
pytest
```
