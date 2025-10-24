using System;
using System.Collections.Generic;
using System.IO;
using System.Threading.Tasks;
using ContentfulUploader.Models;
using ContentfulUploader.Utils;
using FluentAssertions;
using Xunit;

namespace ContentfulUploader.Tests.Utils;

public class FileUtilsTests : IDisposable
{
    private readonly string _tempDirectory;

    public FileUtilsTests()
    {
        _tempDirectory = Path.Combine(Path.GetTempPath(), Guid.NewGuid().ToString());
        Directory.CreateDirectory(_tempDirectory);
    }

    [Fact]
    public async Task DiscoverFilesAsync_ShouldFindFilesInDirectory()
    {
        // Arrange
        File.WriteAllText(Path.Combine(_tempDirectory, "file1.jpg"), "fake image data");
        File.WriteAllText(Path.Combine(_tempDirectory, "file2.png"), "fake image data");
        Directory.CreateDirectory(Path.Combine(_tempDirectory, "subdir"));
        File.WriteAllText(Path.Combine(_tempDirectory, "subdir", "file3.txt"), "fake text data");

        // Act
        var files = await FileUtils.DiscoverFilesAsync(_tempDirectory);

        // Assert
        files.Should().HaveCount(3);
        files.Should().Contain(f => f.Name == "file1.jpg");
        files.Should().Contain(f => f.Name == "file2.png");
        files.Should().Contain(f => f.Name == "file3.txt");
    }

    [Fact]
    public async Task DiscoverFilesAsync_ShouldFilterFilesByPatterns()
    {
        // Arrange
        File.WriteAllText(Path.Combine(_tempDirectory, "file1.jpg"), "fake image data");
        File.WriteAllText(Path.Combine(_tempDirectory, "file2.png"), "fake image data");
        File.WriteAllText(Path.Combine(_tempDirectory, "file3.txt"), "fake text data");

        var patterns = new List<string> { "*.jpg", "*.png" };

        // Act
        var files = await FileUtils.DiscoverFilesAsync(_tempDirectory, patterns);

        // Assert
        files.Should().HaveCount(2);
        files.Should().Contain(f => f.Name == "file1.jpg");
        files.Should().Contain(f => f.Name == "file2.png");
        files.Should().NotContain(f => f.Name == "file3.txt");
    }

    [Fact]
    public void ValidateFile_ShouldReturnTrueForValidFile()
    {
        // Arrange
        var tempFile = Path.Combine(_tempDirectory, "test.txt");
        File.WriteAllText(tempFile, "test content");

        // Act
        var isValid = FileUtils.ValidateFile(tempFile);

        // Assert
        isValid.Should().BeTrue();
    }

    [Fact]
    public void ValidateFile_ShouldReturnFalseForNonExistentFile()
    {
        // Act
        var isValid = FileUtils.ValidateFile("/nonexistent/file.txt");

        // Assert
        isValid.Should().BeFalse();
    }

    [Theory]
    [InlineData("test.jpg", ".jpg")]
    [InlineData("test.PNG", ".png")]
    [InlineData("test", "")]
    [InlineData("test.tar.gz", ".gz")]
    public void GetFileExtension_ShouldReturnCorrectExtension(string filePath, string expectedExtension)
    {
        // Act
        var extension = FileUtils.GetFileExtension(filePath);

        // Assert
        extension.Should().Be(expectedExtension);
    }

    [Theory]
    [InlineData("test.jpg", true)]
    [InlineData("test.jpeg", true)]
    [InlineData("test.png", true)]
    [InlineData("test.gif", true)]
    [InlineData("test.webp", true)]
    [InlineData("test.svg", true)]
    [InlineData("test.txt", false)]
    [InlineData("test.mp4", false)]
    public void IsImageFile_ShouldIdentifyImageFiles(string filePath, bool expected)
    {
        // Act
        var isImage = FileUtils.IsImageFile(filePath);

        // Assert
        isImage.Should().Be(expected);
    }

    [Theory]
    [InlineData("test.mp4", true)]
    [InlineData("test.avi", true)]
    [InlineData("test.mov", true)]
    [InlineData("test.wmv", true)]
    [InlineData("test.flv", true)]
    [InlineData("test.webm", true)]
    [InlineData("test.mkv", true)]
    [InlineData("test.txt", false)]
    [InlineData("test.jpg", false)]
    public void IsVideoFile_ShouldIdentifyVideoFiles(string filePath, bool expected)
    {
        // Act
        var isVideo = FileUtils.IsVideoFile(filePath);

        // Assert
        isVideo.Should().Be(expected);
    }

    [Theory]
    [InlineData("test.mp3", true)]
    [InlineData("test.wav", true)]
    [InlineData("test.flac", true)]
    [InlineData("test.aac", true)]
    [InlineData("test.ogg", true)]
    [InlineData("test.m4a", true)]
    [InlineData("test.txt", false)]
    [InlineData("test.jpg", false)]
    public void IsAudioFile_ShouldIdentifyAudioFiles(string filePath, bool expected)
    {
        // Act
        var isAudio = FileUtils.IsAudioFile(filePath);

        // Assert
        isAudio.Should().Be(expected);
    }

    public void Dispose()
    {
        if (Directory.Exists(_tempDirectory))
        {
            Directory.Delete(_tempDirectory, true);
        }
    }
}