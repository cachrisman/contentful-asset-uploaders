# Example Commands

The following snippets illustrate equivalent invocations across the supported languages. Replace placeholders with real values before running.

```bash
export CONTENTFUL_SPACE_ID="your_space"
export CONTENTFUL_ENV_ID="master"
export CONTENTFUL_CMA_TOKEN="your_token"

# Upload a directory of assets
node: pnpm --filter node exec -- ts-node src/index.ts --dir ./assets --concurrency 5 --verbose
python: python -m contentful_uploader.cli --dir ./assets --concurrency 5 --verbose
ruby: bundle exec exe/contentful-uploader --dir ./assets --concurrency 5 --verbose
php: php bin/contentful-uploader --dir=./assets --concurrency=5 --verbose
csharp: dotnet run --project src/ContentfulUploader -- --dir ./assets --concurrency 5 --verbose
java: ./gradlew :cli:run --args="--dir ./assets --concurrency 5 --verbose"
```

For dry runs, append `--dry-run` to any command. To upload specific files, use `--files file1.jpg,file2.png` instead of `--dir`.
