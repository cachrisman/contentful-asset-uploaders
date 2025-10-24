using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using ContentfulUploader.Models;
using ContentfulUploader.Services;
using FluentAssertions;
using Microsoft.Extensions.Logging;
using Moq;
using Xunit;

namespace ContentfulUploader.Tests.Services;

public class UploadServiceTests
{
    private readonly Mock<ILogger<UploadService>> _mockLogger;
    private readonly UploadOptions _options;

    public UploadServiceTests()
    {
        _mockLogger = new Mock<ILogger<UploadService>>();
        _options = new UploadOptions
        {
            SpaceId = "test-space",
            EnvironmentId = "master",
            AccessToken = "test-token",
            Directory = "/test/dir",
            Concurrency = 2,
            DryRun = false,
            Verbose = false,
            JsonOutput = false,
            Publish = true
        };
    }

    [Fact]
    public async Task UploadAsync_WithDryRun_ShouldSkipActualUpload()
    {
        // Arrange
        _options.DryRun = true;
        var uploadService = new UploadService(_options, _mockLogger.Object);

        // Act
        var stats = await uploadService.UploadAsync();

        // Assert
        stats.Successful.Should().Be(0);
        stats.Failed.Should().Be(0);
        stats.Skipped.Should().BeGreaterThan(0);
    }

    [Fact]
    public async Task UploadAsync_WithEmptyDirectory_ShouldReturnEmptyStats()
    {
        // Arrange
        _options.Directory = "/nonexistent/directory";
        var uploadService = new UploadService(_options, _mockLogger.Object);

        // Act
        var stats = await uploadService.UploadAsync();

        // Assert
        stats.Total.Should().Be(0);
        stats.Successful.Should().Be(0);
        stats.Failed.Should().Be(0);
        stats.Skipped.Should().Be(0);
    }

    [Fact]
    public void CalculateStats_ShouldCalculateCorrectStatistics()
    {
        // Arrange
        var uploadService = new UploadService(_options, _mockLogger.Object);
        var results = new List<UploadResult>
        {
            new() { Success = true, File = "file1.jpg", Size = 1024, Status = UploadStatus.Success },
            new() { Success = true, File = "file2.jpg", Size = 2048, Status = UploadStatus.Success },
            new() { Success = false, File = "file3.jpg", Size = 512, Status = UploadStatus.Failed }
        };

        // Act
        var stats = uploadService.CalculateStats(results, 1.5);

        // Assert
        stats.Total.Should().Be(3);
        stats.Successful.Should().Be(2);
        stats.Failed.Should().Be(1);
        stats.Skipped.Should().Be(0);
        stats.Duration.Should().Be(1.5);
    }
}