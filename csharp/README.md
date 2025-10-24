# Contentful Uploader - C#

A C# CLI tool for uploading and publishing assets to Contentful spaces.

## Features

- Upload individual files or entire directories
- Concurrent uploads with configurable concurrency
- Automatic retry and re-queue of failed uploads
- Automatic publish after successful upload
- Dry-run mode for testing
- Verbose logging and JSON output
- Support for all file types
- Modern .NET 6+ with async/await

## Installation

```bash
# Install dependencies
dotnet restore

# Build the project
dotnet build

# Run the application
dotnet run -- --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets
```

## Usage

### CLI

```bash
# Upload a directory
dotnet run -- --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets

# Upload specific files
dotnet run -- --space YOUR_SPACE_ID --token YOUR_TOKEN --files ./image1.jpg ./image2.png

# Dry run to see what would be uploaded
dotnet run -- --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets --dry-run

# Verbose output with custom concurrency
dotnet run -- --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets --verbose --concurrency 10

# JSON output for scripting
dotnet run -- --space YOUR_SPACE_ID --token YOUR_TOKEN --dir ./assets --json
```

### Environment Variables

You can set these environment variables instead of using CLI flags:

- `CONTENTFUL_SPACE_ID`: Your Contentful Space ID
- `CONTENTFUL_ENV_ID`: Your Contentful Environment ID (defaults to 'master')
- `CONTENTFUL_CMA_TOKEN`: Your Contentful Management API Token

### Programmatic Usage

```csharp
using ContentfulUploader.Models;
using ContentfulUploader.Services;
using Microsoft.Extensions.Logging;

var logger = LoggerFactory.Create(builder => builder.AddConsole())
    .CreateLogger<UploadService>();

var options = new UploadOptions
{
    SpaceId = "your-space-id",
    EnvironmentId = "master",
    AccessToken = "your-token",
    Directory = "./assets",
    Concurrency = 5,
    Publish = true
};

var uploadService = new UploadService(options, logger);
var stats = await uploadService.UploadAsync();

Console.WriteLine($"Uploaded {stats.Successful} files successfully");
```

## CLI Options

| Option | Short | Type | Description | Default |
|--------|-------|------|-------------|---------|
| `--space` | `-s` | string | Contentful Space ID | Required |
| `--env` | `-e` | string | Contentful Environment ID | 'master' |
| `--token` | `-t` | string | Contentful Management API Token | Required |
| `--directory` | `-d` | string | Directory to upload files from | - |
| `--files` | `-f` | array | Specific files to upload | - |
| `--concurrency` | `-c` | int | Number of concurrent uploads | 5 |
| `--dry-run` | - | flag | Show what would be uploaded | false |
| `--verbose` | `-v` | flag | Enable verbose output | false |
| `--json` | - | flag | Output results in JSON format | false |
| `--publish` | - | flag | Publish assets after upload | true |

## Development

```bash
# Install dependencies
dotnet restore

# Run tests
dotnet test

# Run tests with coverage
dotnet test --collect:"XPlat Code Coverage"

# Build the project
dotnet build

# Run the application
dotnet run
```

## Error Handling

The uploader includes robust error handling:

- **Retry Logic**: Automatically retries failed uploads with exponential backoff
- **Rate Limiting**: Respects Contentful's rate limits
- **Network Errors**: Handles transient network issues
- **Validation**: Validates files before upload
- **Logging**: Comprehensive logging with Microsoft.Extensions.Logging

## Examples

### Upload Images from a Directory

```bash
dotnet run -- \
  --space abc123 \
  --token cma-token-xyz \
  --directory ./images \
  --verbose
```

### Upload Specific Files with High Concurrency

```bash
dotnet run -- \
  --space abc123 \
  --token cma-token-xyz \
  --files ./hero.jpg ./logo.png ./banner.svg \
  --concurrency 10
```

### Dry Run to Preview Uploads

```bash
dotnet run -- \
  --space abc123 \
  --token cma-token-xyz \
  --directory ./assets \
  --dry-run \
  --verbose
```

### C# Script Usage

```csharp
using System;
using System.Threading.Tasks;
using ContentfulUploader.Models;
using ContentfulUploader.Services;
using Microsoft.Extensions.Logging;

class Program
{
    static async Task Main(string[] args)
    {
        var logger = LoggerFactory.Create(builder => builder.AddConsole())
            .CreateLogger<UploadService>();

        var options = new UploadOptions
        {
            SpaceId = Environment.GetEnvironmentVariable("CONTENTFUL_SPACE_ID") ?? "",
            EnvironmentId = "master",
            AccessToken = Environment.GetEnvironmentVariable("CONTENTFUL_CMA_TOKEN") ?? "",
            Directory = "./assets",
            Concurrency = 10,
            Verbose = true
        };

        var uploadService = new UploadService(options, logger);
        var stats = await uploadService.UploadAsync();

        Console.WriteLine($"Upload complete: {stats.Successful}/{stats.Total} files uploaded");
        Console.WriteLine($"Duration: {stats.Duration:F2}s");

        if (stats.Failed > 0)
        {
            Console.WriteLine($"Failed uploads: {stats.Failed}");
            Environment.Exit(1);
        }
    }
}
```

## Troubleshooting

### Common Issues

1. **Authentication Error**: Make sure your CMA token has the correct permissions
2. **Space Not Found**: Verify your Space ID is correct
3. **File Not Found**: Check that the file paths are correct and files exist
4. **Rate Limiting**: Reduce concurrency or add delays between requests
5. **Memory Issues**: Increase .NET memory limits for large files

### Debug Mode

Use `--verbose` to see detailed information about each upload:

```bash
dotnet run -- --space abc123 --token xyz --directory ./assets --verbose
```

### JSON Output

For programmatic processing, use `--json` to get structured output:

```bash
dotnet run -- --space abc123 --token xyz --directory ./assets --json > results.json
```

## Requirements

- .NET 6.0+
- Contentful Management API access
- Valid Contentful Space ID and Management API Token

## Architecture

The C# implementation uses:

- **CommandLineParser**: For CLI argument parsing
- **Contentful.CMA.Sdk**: For API interactions
- **Microsoft.Extensions.Logging**: For logging
- **xUnit**: For testing
- **FluentAssertions**: For test assertions
- **Moq**: For mocking in tests