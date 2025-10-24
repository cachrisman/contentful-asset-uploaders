package com.contentful.uploader.util;

import com.contentful.uploader.model.FileInfo;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class FileUtilsTest {

    @TempDir
    Path tempDir;

    @Test
    void discoverFiles_ShouldFindFilesInDirectory() throws IOException {
        // Arrange
        Files.write(tempDir.resolve("file1.jpg"), "fake image data".getBytes());
        Files.write(tempDir.resolve("file2.png"), "fake image data".getBytes());
        Files.createDirectory(tempDir.resolve("subdir"));
        Files.write(tempDir.resolve("subdir/file3.txt"), "fake text data".getBytes());

        // Act
        List<FileInfo> files = FileUtils.discoverFiles(tempDir.toString(), null);

        // Assert
        assertThat(files).hasSize(3);
        assertThat(files).extracting(FileInfo::getName)
                .contains("file1.jpg", "file2.png", "file3.txt");
    }

    @Test
    void discoverFiles_ShouldFilterFilesByPatterns() throws IOException {
        // Arrange
        Files.write(tempDir.resolve("file1.jpg"), "fake image data".getBytes());
        Files.write(tempDir.resolve("file2.png"), "fake image data".getBytes());
        Files.write(tempDir.resolve("file3.txt"), "fake text data".getBytes());

        List<String> patterns = Arrays.asList("*.jpg", "*.png");

        // Act
        List<FileInfo> files = FileUtils.discoverFiles(tempDir.toString(), patterns);

        // Assert
        assertThat(files).hasSize(2);
        assertThat(files).extracting(FileInfo::getName)
                .contains("file1.jpg", "file2.png")
                .doesNotContain("file3.txt");
    }

    @Test
    void validateFile_ShouldReturnTrueForValidFile() throws IOException {
        // Arrange
        Path tempFile = tempDir.resolve("test.txt");
        Files.write(tempFile, "test content".getBytes());

        // Act
        boolean isValid = FileUtils.validateFile(tempFile.toString());

        // Assert
        assertThat(isValid).isTrue();
    }

    @Test
    void validateFile_ShouldReturnFalseForNonExistentFile() {
        // Act
        boolean isValid = FileUtils.validateFile("/nonexistent/file.txt");

        // Assert
        assertThat(isValid).isFalse();
    }

    @Test
    void getFileExtension_ShouldReturnCorrectExtension() {
        assertThat(FileUtils.getFileExtension("test.jpg")).isEqualTo(".jpg");
        assertThat(FileUtils.getFileExtension("test.PNG")).isEqualTo(".png");
        assertThat(FileUtils.getFileExtension("test")).isEqualTo("");
        assertThat(FileUtils.getFileExtension("test.tar.gz")).isEqualTo(".gz");
    }

    @Test
    void isImageFile_ShouldIdentifyImageFiles() {
        assertThat(FileUtils.isImageFile("test.jpg")).isTrue();
        assertThat(FileUtils.isImageFile("test.jpeg")).isTrue();
        assertThat(FileUtils.isImageFile("test.png")).isTrue();
        assertThat(FileUtils.isImageFile("test.gif")).isTrue();
        assertThat(FileUtils.isImageFile("test.webp")).isTrue();
        assertThat(FileUtils.isImageFile("test.svg")).isTrue();
        assertThat(FileUtils.isImageFile("test.txt")).isFalse();
        assertThat(FileUtils.isImageFile("test.mp4")).isFalse();
    }

    @Test
    void isVideoFile_ShouldIdentifyVideoFiles() {
        assertThat(FileUtils.isVideoFile("test.mp4")).isTrue();
        assertThat(FileUtils.isVideoFile("test.avi")).isTrue();
        assertThat(FileUtils.isVideoFile("test.mov")).isTrue();
        assertThat(FileUtils.isVideoFile("test.wmv")).isTrue();
        assertThat(FileUtils.isVideoFile("test.flv")).isTrue();
        assertThat(FileUtils.isVideoFile("test.webm")).isTrue();
        assertThat(FileUtils.isVideoFile("test.mkv")).isTrue();
        assertThat(FileUtils.isVideoFile("test.txt")).isFalse();
        assertThat(FileUtils.isVideoFile("test.jpg")).isFalse();
    }

    @Test
    void isAudioFile_ShouldIdentifyAudioFiles() {
        assertThat(FileUtils.isAudioFile("test.mp3")).isTrue();
        assertThat(FileUtils.isAudioFile("test.wav")).isTrue();
        assertThat(FileUtils.isAudioFile("test.flac")).isTrue();
        assertThat(FileUtils.isAudioFile("test.aac")).isTrue();
        assertThat(FileUtils.isAudioFile("test.ogg")).isTrue();
        assertThat(FileUtils.isAudioFile("test.m4a")).isTrue();
        assertThat(FileUtils.isAudioFile("test.txt")).isFalse();
        assertThat(FileUtils.isAudioFile("test.jpg")).isFalse();
    }
}