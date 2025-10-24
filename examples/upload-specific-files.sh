#!/bin/bash

# Example: Upload specific files to Contentful
# This script demonstrates uploading individual files with custom concurrency

# Set your Contentful credentials
export CONTENTFUL_SPACE_ID="your-space-id"
export CONTENTFUL_ENV_ID="master"
export CONTENTFUL_CMA_TOKEN="your-cma-token"

# Specific files to upload
FILE1="./images/hero.jpg"
FILE2="./images/logo.png"
FILE3="./images/banner.svg"

echo "Uploading specific files..."

# Choose your language implementation:

# TypeScript/Node.js
cd ts && npm run dev -- --files "${FILE1}" "${FILE2}" "${FILE3}" --concurrency 10 --verbose

# Python
# cd python && python -m contentful_uploader.cli --files "${FILE1}" "${FILE2}" "${FILE3}" --concurrency 10 --verbose

# Ruby
# cd ruby && bundle exec exe/contentful-upload --files "${FILE1}" "${FILE2}" "${FILE3}" --concurrency 10 --verbose

# PHP
# cd php && php bin/contentful-upload --files "${FILE1}" "${FILE2}" "${FILE3}" --concurrency 10 --verbose

# C#
# cd csharp && dotnet run -- --files "${FILE1}" "${FILE2}" "${FILE3}" --concurrency 10 --verbose

# Java
# cd java && mvn exec:java -Dexec.args="--files ${FILE1},${FILE2},${FILE3} --concurrency 10 --verbose"

