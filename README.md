# Contentful Uploaders Monorepo

A multi-language monorepo containing CLI tools and modules for uploading and publishing assets to a Contentful space environment. Implementations are available in TypeScript (Node), Python, Ruby, PHP, C#, and Java. All tools provide consistent functionality and developer experience across languages.

## Overview

This monorepo provides a unified set of CLI tools for uploading assets to Contentful across six different programming languages. Each implementation offers identical functionality with language-specific optimizations and best practices.

## Language Implementations

### TypeScript/Node.js
- **Location**: `./node/`
- **CLI**: `contentful-upload`
- **Features**: Async/await, TypeScript, Jest testing
- **Dependencies**: contentful-management, yargs, p-limit

### Python
- **Location**: `./python/`
- **CLI**: `contentful-upload`
- **Features**: Async/await, Click CLI, pytest testing
- **Dependencies**: contentful-management, click, requests

### Ruby
- **Location**: `./ruby/`
- **CLI**: `contentful-upload`
- **Features**: Thread-safe concurrency, Thor CLI, RSpec testing
- **Dependencies**: contentful-management, thor, concurrent-ruby

### PHP
- **Location**: `./php/`
- **CLI**: `contentful-upload`
- **Features**: Symfony Console, Monolog logging, PHPUnit testing
- **Dependencies**: contentful/management, symfony/console

### C#
- **Location**: `./csharp/`
- **CLI**: `contentful-upload`
- **Features**: .NET 6+, CommandLineParser, xUnit testing
- **Dependencies**: Contentful.CMA.Sdk, CommandLineParser

### Java
- **Location**: `./java/`
- **CLI**: `contentful-upload`
- **Features**: Java 11+, Picocli, JUnit 5 testing
- **Dependencies**: com.contentful.java:cma, picocli

## Installation and Usage

### Prerequisites
- Node.js 18+ (for TypeScript)
- Python 3.8+ (for Python)
- Ruby 2.7+ (for Ruby)
- PHP 7.4+ (for PHP)
- .NET 6+ (for C#)
- Java 11+ (for Java)

### Quick Start

1. **Clone the repository**:
   ```bash
   git clone https://github.com/your-org/contentful-uploaders.git
   cd contentful-uploaders
   ```

2. **Choose your language** and navigate to the appropriate directory:
   ```bash
   cd node        # TypeScript/Node.js
   cd python      # Python
   cd ruby        # Ruby
   cd php         # PHP
   cd csharp      # C#
   cd java        # Java
   ```

3. **Install dependencies** (see individual README files for details)

4. **Set environment variables**:
   ```bash
   export CONTENTFUL_SPACE_ID="your-space-id"
   export CONTENTFUL_ENV_ID="master"
   export CONTENTFUL_CMA_TOKEN="your-cma-token"
   ```

5. **Upload assets**:
   ```bash
   # Upload a directory
   contentful-upload --dir ./assets

   # Upload specific files
   contentful-upload --files ./image1.jpg ./image2.png

   # Dry run to preview
   contentful-upload --dir ./assets --dry-run
   ```

## Common Features

All implementations provide:

- **Concurrent Uploads**: Configurable concurrency for optimal performance
- **Retry Logic**: Automatic retry with exponential backoff for failed uploads
- **Dry Run Mode**: Preview what would be uploaded without making changes
- **Verbose Logging**: Detailed output for debugging and monitoring
- **JSON Output**: Machine-readable output for scripting and automation
- **File Discovery**: Automatic discovery of files in directories
- **Error Handling**: Comprehensive error handling and reporting
- **Rate Limiting**: Respects Contentful's rate limits

## CLI Options

| Option | Short | Type | Description | Default |
|--------|-------|------|-------------|---------|
| `--space` | `-s` | string | Contentful Space ID | Required |
| `--env` | `-e` | string | Contentful Environment ID | 'master' |
| `--token` | `-t` | string | Contentful Management API Token | Required |
| `--dir` | `-d` | string | Directory to upload files from | - |
| `--files` | `-f` | array | Specific files to upload | - |
| `--concurrency` | `-c` | int | Number of concurrent uploads | 5 |
| `--dry-run` | - | flag | Show what would be uploaded | false |
| `--verbose` | `-v` | flag | Enable verbose output | false |
| `--json` | - | flag | Output results in JSON format | false |
| `--publish` | - | flag | Publish assets after upload | true |

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## Testing and CI

Each language implementation includes:
- Unit tests with appropriate testing frameworks
- Integration tests for API interactions
- Linting and code formatting
- CI/CD workflows for automated testing

## License

MIT License - see [LICENSE](LICENSE) file for details.