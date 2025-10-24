#!/bin/bash

# Example: Upload all files from a directory to Contentful
# This script demonstrates uploading assets from a directory with verbose output

# Set your Contentful credentials
export CONTENTFUL_SPACE_ID="your-space-id"
export CONTENTFUL_ENV_ID="master"
export CONTENTFUL_CMA_TOKEN="your-cma-token"

# Example directory with assets
ASSETS_DIR="./my-assets"

# Upload with verbose output
echo "Uploading assets from ${ASSETS_DIR}..."

# Choose your language implementation:

# TypeScript/Node.js
cd ts && npm run dev -- --dir "${ASSETS_DIR}" --verbose

# Python
# cd python && python -m contentful_uploader.cli --dir "${ASSETS_DIR}" --verbose

# Ruby
# cd ruby && bundle exec exe/contentful-upload --dir "${ASSETS_DIR}" --verbose

# PHP
# cd php && php bin/contentful-upload --dir "${ASSETS_DIR}" --verbose

# C#
# cd csharp && dotnet run -- --directory "${ASSETS_DIR}" --verbose

# Java
# cd java && mvn exec:java -Dexec.args="--directory ${ASSETS_DIR} --verbose"

