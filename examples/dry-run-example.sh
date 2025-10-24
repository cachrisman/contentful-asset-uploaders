#!/bin/bash

# Example: Dry run to preview what would be uploaded
# This script demonstrates using dry-run mode to preview uploads without actually uploading

# Set your Contentful credentials
export CONTENTFUL_SPACE_ID="your-space-id"
export CONTENTFUL_ENV_ID="master"
export CONTENTFUL_CMA_TOKEN="your-cma-token"

# Directory to preview
ASSETS_DIR="./my-assets"

echo "Previewing uploads (dry run mode)..."

# Choose your language implementation:

# TypeScript/Node.js
cd ts && npm run dev -- --dir "${ASSETS_DIR}" --dry-run --verbose

# Python
# cd python && python -m contentful_uploader.cli --dir "${ASSETS_DIR}" --dry-run --verbose

# Ruby
# cd ruby && bundle exec exe/contentful-upload --dir "${ASSETS_DIR}" --dry-run --verbose

# PHP
# cd php && php bin/contentful-upload --dir "${ASSETS_DIR}" --dry-run --verbose

# C#
# cd csharp && dotnet run -- --directory "${ASSETS_DIR}" --dry-run --verbose

# Java
# cd java && mvn exec:java -Dexec.args="--directory ${ASSETS_DIR} --dry-run --verbose"

