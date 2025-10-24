# Contentful Asset Uploaders

## Overview

Contentful Asset Uploaders is a Turborepo-based monorepo that delivers a consistent command-line experience for uploading and publishing assets to Contentful across six different languages: TypeScript, Python, Ruby, PHP, C#, and Java. Each implementation shares the same CLI flags, behaviors, retry strategies, and output modes, making it easy to choose the runtime that best suits your deployment environment.

The tools handle uploading individual files or entire directories, perform concurrent uploads with configurable throttling, automatically retry transient failures with exponential backoff, and publish assets after successful uploads. Dry-run and verbose flags allow you to explore behavior without modifying data, and JSON mode returns structured output for programmatic usage.

## Language Implementations

This monorepo contains parallel implementations with shared functionality in the following directories:

- [`node/`](node/) – TypeScript CLI built with yargs and the Contentful Management SDK
- [`python/`](python/) – Python CLI using Click and the Contentful Management SDK
- [`ruby/`](ruby/) – Ruby CLI powered by Thor and the Contentful Management SDK
- [`php/`](php/) – PHP CLI constructed with Symfony Console and the Contentful Management SDK
- [`csharp/`](csharp/) – .NET CLI leveraging the Contentful .NET Management SDK
- [`java/`](java/) – Java CLI utilizing the Contentful Java CMA SDK

Each language folder contains a README with setup instructions, examples, troubleshooting tips, and testing guidance.

## Installation and Usage

1. Install the prerequisites for the language(s) you intend to use (Node.js, Python, Ruby, PHP, .NET SDK, Java).
2. Copy `.env.example` to `.env` and provide values for the following variables:
   - `CONTENTFUL_SPACE_ID`
   - `CONTENTFUL_ENV_ID`
   - `CONTENTFUL_CMA_TOKEN`
3. Run the language-specific CLI from its subproject directory. For example:

```bash
# TypeScript CLI
pnpm install
pnpm turbo run build --filter=@contentful-uploaders/node
pnpm --filter @contentful-uploaders/node exec -- ts-node src/index.ts --space $CONTENTFUL_SPACE_ID --env $CONTENTFUL_ENV_ID --token $CONTENTFUL_CMA_TOKEN --dir ./assets

# Python CLI
cd python
pip install -e .[dev]
python -m contentful_uploader.cli --space $CONTENTFUL_SPACE_ID --env $CONTENTFUL_ENV_ID --token $CONTENTFUL_CMA_TOKEN --dir ./assets
```

All CLIs support these flags:

```
--space <id>        Contentful space ID (or CONTENTFUL_SPACE_ID)
--env <id>          Contentful environment ID (or CONTENTFUL_ENV_ID)
--token <token>     Contentful CMA access token (or CONTENTFUL_CMA_TOKEN)
--dir <path>        Directory containing files to upload
--files <paths>     Comma-separated list of files to upload
--concurrency <n>   Maximum concurrent uploads (default varies per implementation)
--dry-run           Simulate uploads without sending data
--verbose           Increase logging verbosity
--json              Emit JSON-formatted summaries
```

## Contributing

1. Fork the repository and create a branch.
2. Run `pnpm install` to install root dependencies and set up Turborepo tooling.
3. Add or update language implementations while keeping parity with the shared contract.
4. Run `pnpm turbo run lint test` to ensure all linting and test suites pass.
5. Submit a pull request with a description of your changes.

Please follow the code style enforced by ESLint, Prettier, and the language-specific linters configured in each subproject.

## Testing and CI

Testing is orchestrated by Turborepo and GitHub Actions. Each implementation provides unit tests covering CLI parsing, file discovery, retry behavior, dry-run execution, and error handling.

- TypeScript tests run with Jest.
- Python tests use pytest.
- Ruby tests use RSpec.
- PHP tests use PHPUnit.
- C# tests use xUnit.
- Java tests use JUnit.

Use `pnpm turbo run test` to execute all test suites locally. The GitHub Actions workflow defined in `.github/workflows/build-and-test.yml` runs on every push and pull request, executing installation, linting, building, and testing for each language.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.
