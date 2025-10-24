#!/bin/bash

# Example: Upload with JSON output for scripting
# This script demonstrates using JSON output mode for automation and scripting

# Set your Contentful credentials
export CONTENTFUL_SPACE_ID="your-space-id"
export CONTENTFUL_ENV_ID="master"
export CONTENTFUL_CMA_TOKEN="your-cma-token"

# Directory to upload
ASSETS_DIR="./my-assets"

echo "Uploading assets with JSON output..."

# Choose your language implementation:

# TypeScript/Node.js
cd ts && npm run dev -- --dir "${ASSETS_DIR}" --json > upload-results.json

# Python
# cd python && python -m contentful_uploader.cli --dir "${ASSETS_DIR}" --json > upload-results.json

# Ruby
# cd ruby && bundle exec exe/contentful-upload --dir "${ASSETS_DIR}" --json > upload-results.json

# PHP
# cd php && php bin/contentful-upload --dir "${ASSETS_DIR}" --json > upload-results.json

# C#
# cd csharp && dotnet run -- --directory "${ASSETS_DIR}" --json > upload-results.json

# Java
# cd java && mvn exec:java -Dexec.args="--directory ${ASSETS_DIR} --json" > upload-results.json

# Process the JSON output
echo "Upload complete. Results saved to upload-results.json"

# Example: Parse JSON to check for failures
if command -v jq &> /dev/null; then
    FAILED=$(jq '.stats.failed' upload-results.json)
    if [ "$FAILED" -gt 0 ]; then
        echo "Warning: $FAILED uploads failed"
        exit 1
    else
        echo "All uploads successful!"
    fi
else
    echo "Install 'jq' to parse JSON output"
fi

