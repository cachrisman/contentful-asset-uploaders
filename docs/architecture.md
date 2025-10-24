# Architecture Documentation

## Overview

The Contentful Uploaders monorepo implements a consistent architecture across six programming languages, providing identical functionality while leveraging language-specific best practices and patterns.

## Core Architecture

### Shared Components

Each language implementation follows a consistent architectural pattern with these core components:

1. **CLI Interface**: Command-line argument parsing and user interaction
2. **Upload Service**: Main orchestration logic for file uploads
3. **Contentful Service**: API client wrapper for Contentful Management API
4. **File Utils**: File discovery, validation, and type detection
5. **Retry Utils**: Exponential backoff retry logic for failed operations
6. **Models**: Data structures for configuration and results

### Data Flow

```
CLI Input → Upload Options → File Discovery → Concurrent Upload → Retry Logic → Contentful API → Results
```

## Language-Specific Implementations

### TypeScript/Node.js
- **Concurrency**: `p-limit` for controlled concurrency
- **CLI**: `yargs` for argument parsing
- **Testing**: Jest with mocking
- **Async**: Native async/await with Promise.allSettled

### Python
- **Concurrency**: `asyncio` with semaphores
- **CLI**: `click` for argument parsing
- **Testing**: `pytest` with async support
- **Async**: Native async/await with asyncio.gather

### Ruby
- **Concurrency**: `concurrent-ruby` with thread pools
- **CLI**: `thor` for argument parsing
- **Testing**: RSpec with mocking
- **Async**: Thread-based concurrency with futures

### PHP
- **Concurrency**: Manual chunking with array_chunk
- **CLI**: `symfony/console` for argument parsing
- **Testing**: PHPUnit with mocking
- **Async**: Synchronous with process-based concurrency

### C#
- **Concurrency**: `SemaphoreSlim` for controlled concurrency
- **CLI**: `CommandLineParser` for argument parsing
- **Testing**: xUnit with FluentAssertions
- **Async**: Native async/await with Task.WhenAll

### Java
- **Concurrency**: `ExecutorService` with thread pools
- **CLI**: `picocli` for argument parsing
- **Testing**: JUnit 5 with AssertJ
- **Async**: CompletableFuture with thread pools

## Retry Logic

All implementations use a consistent retry strategy:

1. **Exponential Backoff**: Base delay increases exponentially with each retry
2. **Jitter**: Random variation to prevent thundering herd
3. **Max Retries**: Configurable maximum retry attempts (default: 3)
4. **Retryable Errors**: Network errors, rate limits, and 5xx HTTP status codes

### Retry Configuration
- **Base Delay**: 1 second
- **Max Delay**: 30 seconds
- **Backoff Factor**: 2.0
- **Jitter**: 10-30% of calculated delay

## Error Handling

### Error Categories

1. **Validation Errors**: Invalid files, missing parameters
2. **Network Errors**: Connection failures, timeouts
3. **API Errors**: Authentication, rate limiting, server errors
4. **File System Errors**: Missing files, permission issues

### Error Response Strategy

- **Immediate Failure**: Validation errors, authentication failures
- **Retry with Backoff**: Network errors, rate limits, server errors
- **Log and Continue**: Non-critical file system errors

## File Discovery

### Supported Patterns

- **Directory Recursion**: Recursive traversal of directory trees
- **Pattern Matching**: Glob-style pattern filtering
- **File Validation**: Size, existence, and type validation
- **MIME Type Detection**: Automatic content type detection

### File Type Detection

- **Images**: jpg, jpeg, png, gif, webp, svg, bmp, tiff
- **Videos**: mp4, avi, mov, wmv, flv, webm, mkv
- **Audio**: mp3, wav, flac, aac, ogg, m4a

## Concurrency Model

### Concurrency Control

Each implementation uses language-appropriate concurrency primitives:

- **TypeScript**: `p-limit` with Promise-based concurrency
- **Python**: `asyncio.Semaphore` with async/await
- **Ruby**: `Concurrent::FixedThreadPool` with futures
- **PHP**: Manual chunking with array processing
- **C#**: `SemaphoreSlim` with async/await
- **Java**: `ExecutorService` with `CompletableFuture`

### Concurrency Limits

- **Default**: 5 concurrent uploads
- **Configurable**: Via `--concurrency` parameter
- **Rate Limiting**: Respects Contentful API limits
- **Memory Management**: Bounded concurrency prevents memory issues

## API Integration

### Contentful Management API

All implementations use the official Contentful Management SDK for their respective languages:

1. **Authentication**: CMA token-based authentication
2. **Space Access**: Space and environment resolution
3. **Upload Process**: File upload → Asset creation → Processing → Publishing
4. **Error Handling**: SDK-specific error handling and retry logic

### Upload Process

1. **File Validation**: Check file existence, size, and type
2. **Upload Creation**: Create upload resource in Contentful
3. **Asset Creation**: Create asset with file reference
4. **Processing**: Process asset for all locales
5. **Publishing**: Publish asset (if enabled)

## Configuration

### Environment Variables

- `CONTENTFUL_SPACE_ID`: Contentful Space ID
- `CONTENTFUL_ENV_ID`: Contentful Environment ID (default: 'master')
- `CONTENTFUL_CMA_TOKEN`: Contentful Management API Token

### CLI Options

All implementations support identical CLI options with language-appropriate parsing:

- `--space`, `-s`: Space ID
- `--env`, `-e`: Environment ID
- `--token`, `-t`: CMA Token
- `--dir`, `-d`: Directory path
- `--files`, `-f`: File list
- `--concurrency`, `-c`: Concurrency level
- `--dry-run`: Preview mode
- `--verbose`, `-v`: Verbose output
- `--json`: JSON output
- `--publish`: Publish assets

## Testing Strategy

### Test Categories

1. **Unit Tests**: Individual component testing
2. **Integration Tests**: API interaction testing
3. **End-to-End Tests**: Full workflow testing
4. **Performance Tests**: Concurrency and load testing

### Test Coverage

- **File Utils**: File discovery, validation, type detection
- **Retry Logic**: Error handling, backoff calculation
- **Upload Service**: Orchestration, concurrency control
- **CLI Interface**: Argument parsing, error handling

## Performance Considerations

### Memory Management

- **Streaming**: Large file handling without loading into memory
- **Bounded Concurrency**: Prevent memory exhaustion
- **Garbage Collection**: Language-specific optimization

### Network Optimization

- **Connection Pooling**: Reuse HTTP connections
- **Timeout Configuration**: Appropriate timeouts for different operations
- **Rate Limiting**: Respect API rate limits

### CPU Optimization

- **Async Processing**: Non-blocking I/O operations
- **Thread Pool Management**: Efficient thread utilization
- **Batch Processing**: Group operations where possible

## Security Considerations

### Authentication

- **Token Security**: Secure handling of CMA tokens
- **Environment Variables**: Safe storage of credentials
- **Input Validation**: Sanitization of file paths and parameters

### File Security

- **Path Validation**: Prevent directory traversal attacks
- **File Type Validation**: Ensure only expected file types
- **Size Limits**: Prevent abuse with large file uploads

## Monitoring and Logging

### Logging Levels

- **ERROR**: Critical failures requiring attention
- **WARN**: Non-critical issues and retries
- **INFO**: General progress information
- **DEBUG**: Detailed debugging information

### Metrics

- **Upload Success Rate**: Percentage of successful uploads
- **Average Upload Time**: Time per file upload
- **Retry Count**: Number of retries per upload
- **Error Distribution**: Types and frequency of errors

## Future Enhancements

### Planned Features

1. **Progress Bars**: Visual upload progress indication
2. **Resume Capability**: Resume interrupted uploads
3. **Batch Operations**: Group multiple operations
4. **Webhook Integration**: Event-driven processing
5. **Plugin System**: Extensible functionality

### Performance Improvements

1. **Parallel Processing**: Multi-threaded file processing
2. **Caching**: Metadata and configuration caching
3. **Compression**: File compression before upload
4. **Delta Uploads**: Only upload changed files