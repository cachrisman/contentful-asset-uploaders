# Contentful Uploader - Java

A Java CLI tool for uploading and publishing assets to Contentful spaces.

## Features

- Upload individual files or entire directories
- Concurrent uploads with configurable concurrency
- Automatic retry and re-queue of failed uploads
- Automatic publish after successful upload
- Dry-run mode for testing
- Verbose logging and JSON output
- Support for all file types
- Modern Java 11+ with async processing

## Installation

```bash
# Install dependencies
mvn clean install

# Build the project
mvn package

# Run the application
java -jar target/contentful-uploader-1.0.0.jar --space YOUR_SPACE_ID --token YOUR_TOKEN --directory ./assets
```

## Usage

### CLI

```bash
# Upload a directory
java -jar target/contentful-uploader-1.0.0.jar --space YOUR_SPACE_ID --token YOUR_TOKEN --directory ./assets

# Upload specific files
java -jar target/contentful-uploader-1.0.0.jar --space YOUR_SPACE_ID --token YOUR_TOKEN --files ./image1.jpg,./image2.png

# Dry run to see what would be uploaded
java -jar target/contentful-uploader-1.0.0.jar --space YOUR_SPACE_ID --token YOUR_TOKEN --directory ./assets --dry-run

# Verbose output with custom concurrency
java -jar target/contentful-uploader-1.0.0.jar --space YOUR_SPACE_ID --token YOUR_TOKEN --directory ./assets --verbose --concurrency 10

# JSON output for scripting
java -jar target/contentful-uploader-1.0.0.jar --space YOUR_SPACE_ID --token YOUR_TOKEN --directory ./assets --json
```

### Environment Variables

You can set these environment variables instead of using CLI flags:

- `CONTENTFUL_SPACE_ID`: Your Contentful Space ID
- `CONTENTFUL_ENV_ID`: Your Contentful Environment ID (defaults to 'master')
- `CONTENTFUL_CMA_TOKEN`: Your Contentful Management API Token

### Programmatic Usage

```java
import com.contentful.uploader.model.UploadOptions;
import com.contentful.uploader.service.UploadService;

public class Example {
    public static void main(String[] args) {
        UploadOptions options = new UploadOptions("your-space-id", "master", "your-token");
        options.setDirectory("./assets");
        options.setConcurrency(5);
        options.setPublish(true);

        UploadService uploadService = new UploadService(options);
        try {
            UploadStats stats = uploadService.upload();
            System.out.println("Uploaded " + stats.getSuccessful() + " files successfully");
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

## CLI Options

| Option | Short | Type | Description | Default |
|--------|-------|------|-------------|---------|
| `--space` | `-s` | string | Contentful Space ID | Required |
| `--env` | `-e` | string | Contentful Environment ID | 'master' |
| `--token` | `-t` | string | Contentful Management API Token | Required |
| `--directory` | `-d` | string | Directory to upload files from | - |
| `--files` | `-f` | array | Specific files to upload (comma-separated) | - |
| `--concurrency` | `-c` | int | Number of concurrent uploads | 5 |
| `--dry-run` | - | flag | Show what would be uploaded | false |
| `--verbose` | `-v` | flag | Enable verbose output | false |
| `--json` | - | flag | Output results in JSON format | false |
| `--publish` | - | flag | Publish assets after upload | true |

## Development

```bash
# Install dependencies
mvn clean install

# Run tests
mvn test

# Run tests with coverage
mvn test jacoco:report

# Build the project
mvn package

# Run the application
mvn exec:java -Dexec.mainClass="com.contentful.uploader.ContentfulUploader" -Dexec.args="--space abc123 --token xyz --directory ./assets"
```

## Error Handling

The uploader includes robust error handling:

- **Retry Logic**: Automatically retries failed uploads with exponential backoff
- **Rate Limiting**: Respects Contentful's rate limits
- **Network Errors**: Handles transient network issues
- **Validation**: Validates files before upload
- **Logging**: Comprehensive logging with SLF4J and Logback

## Examples

### Upload Images from a Directory

```bash
java -jar target/contentful-uploader-1.0.0.jar \
  --space abc123 \
  --token cma-token-xyz \
  --directory ./images \
  --verbose
```

### Upload Specific Files with High Concurrency

```bash
java -jar target/contentful-uploader-1.0.0.jar \
  --space abc123 \
  --token cma-token-xyz \
  --files ./hero.jpg,./logo.png,./banner.svg \
  --concurrency 10
```

### Dry Run to Preview Uploads

```bash
java -jar target/contentful-uploader-1.0.0.jar \
  --space abc123 \
  --token cma-token-xyz \
  --directory ./assets \
  --dry-run \
  --verbose
```

### Java Application Usage

```java
import com.contentful.uploader.model.UploadOptions;
import com.contentful.uploader.service.UploadService;

public class ContentfulUploaderApp {
    public static void main(String[] args) {
        String spaceId = System.getenv("CONTENTFUL_SPACE_ID");
        String accessToken = System.getenv("CONTENTFUL_CMA_TOKEN");
        
        if (spaceId == null || accessToken == null) {
            System.err.println("Missing required environment variables");
            System.exit(1);
        }

        UploadOptions options = new UploadOptions(spaceId, "master", accessToken);
        options.setDirectory("./assets");
        options.setConcurrency(10);
        options.setVerbose(true);

        UploadService uploadService = new UploadService(options);
        try {
            UploadStats stats = uploadService.upload();
            
            System.out.println("Upload complete: " + stats.getSuccessful() + "/" + stats.getTotal() + " files uploaded");
            System.out.println("Duration: " + String.format("%.2f", stats.getDuration()) + "s");

            if (stats.getFailed() > 0) {
                System.out.println("Failed uploads: " + stats.getFailed());
                System.exit(1);
            }
        } catch (IOException e) {
            System.err.println("Upload failed: " + e.getMessage());
            e.printStackTrace();
            System.exit(1);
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
5. **Memory Issues**: Increase JVM heap size for large files

### Debug Mode

Use `--verbose` to see detailed information about each upload:

```bash
java -jar target/contentful-uploader-1.0.0.jar --space abc123 --token xyz --directory ./assets --verbose
```

### JSON Output

For programmatic processing, use `--json` to get structured output:

```bash
java -jar target/contentful-uploader-1.0.0.jar --space abc123 --token xyz --directory ./assets --json > results.json
```

## Requirements

- Java 11+
- Maven 3.6+
- Contentful Management API access
- Valid Contentful Space ID and Management API Token

## Architecture

The Java implementation uses:

- **Picocli**: For CLI argument parsing
- **Contentful CMA SDK**: For API interactions
- **SLF4J + Logback**: For logging
- **JUnit 5**: For testing
- **AssertJ**: For test assertions
- **Mockito**: For mocking in tests