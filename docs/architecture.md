# Architecture Overview

This document explains the shared design of the Contentful Asset Uploaders monorepo and how parity across all language implementations is maintained.

## Core Concepts

1. **Configuration Contract** – Every CLI accepts the same set of flags and environment variables. Each implementation merges CLI options with environment defaults using the same precedence rules: explicit flag > environment variable > configuration file (if provided) > default.
2. **File Discovery** – A shared algorithm searches for files using either the `--dir` argument (recursively discovering regular files) or a `--files` comma-separated list. All implementations ignore hidden directories by default and sort files for deterministic ordering.
3. **Upload Workflow** – Each CLI performs the following steps:
   1. Resolve configuration and validate credentials.
   2. Discover files and enqueue upload jobs.
   3. Process jobs concurrently with a bounded worker pool.
   4. Upload the binary to Contentful, create an asset, publish the asset, and capture metadata.
   5. Retry transient failures with exponential backoff and jitter, rescheduling jobs up to the configured retry count.
   6. Emit a summary report in human-readable or JSON format.
4. **Error Handling** – All implementations wrap SDK errors to extract rate-limit information and HTTP status codes. Rate-limited requests are retried with exponential backoff while respecting the `X-Contentful-RateLimit-Reset` header when present.
5. **Dry-Run Support** – When `--dry-run` is provided, network calls are skipped and the workflow reports what would happen. Tests assert that no upload method is invoked in dry-run mode.

## Shared Packages and Tooling

- **Turborepo** orchestrates builds, tests, and linting across all subprojects.
- **Examples** in [`examples/`](../examples) demonstrate cross-language invocations and expected output.
- **GitHub Actions** pipelines run linting, builds, and tests for every language.
- **Pre-commit Hooks** ensure formatting and linting are executed before commits across supported languages.

## Extensibility

The upload workflow is deliberately modular in each language implementation:

- The concurrency control is encapsulated in reusable helpers (for example, TypeScript uses a limiter utility and Python relies on a thread pool executor) so each language can honor the same concurrency flag.
- Retry logic is abstracted into utility modules (`retry.ts`, `retry.py`, etc.) with identical configuration defaults.
- Output formatting is centralized to keep parity between human-readable and JSON responses.

To add support for another language or extend existing functionality, follow these guidelines:

1. Mirror the configuration schema and reuse the same option names.
2. Port the retry, file discovery, and reporting helpers.
3. Add tests covering CLI parsing, dry-run execution, retry behavior, and error handling.
4. Update documentation and CI workflows to include the new implementation.
