package com.contentful.uploader.service;

import com.contentful.uploader.model.FileInfo;
import com.contentful.uploader.model.UploadOptions;
import com.contentful.uploader.model.UploadResult;
import com.contentful.uploader.model.UploadStats;
import com.contentful.uploader.model.UploadStatus;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.io.IOException;
import java.util.Arrays;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class UploadServiceTest {

    @Mock
    private ContentfulService contentfulService;

    private UploadOptions options;
    private UploadService uploadService;

    @BeforeEach
    void setUp() {
        options = new UploadOptions("test-space", "master", "test-token");
        options.setDirectory("/test/dir");
        options.setConcurrency(2);
        options.setDryRun(false);
        options.setVerbose(false);
        options.setJsonOutput(false);
        options.setPublish(true);

        uploadService = new UploadService(options);
    }

    @Test
    void upload_WithDryRun_ShouldSkipActualUpload() throws IOException {
        // Arrange
        options.setDryRun(true);

        // Act
        UploadStats stats = uploadService.upload();

        // Assert
        assertThat(stats.getSuccessful()).isZero();
        assertThat(stats.getFailed()).isZero();
        assertThat(stats.getSkipped()).isGreaterThan(0);
    }

    @Test
    void upload_WithEmptyDirectory_ShouldReturnEmptyStats() throws IOException {
        // Arrange
        options.setDirectory("/nonexistent/directory");

        // Act
        UploadStats stats = uploadService.upload();

        // Assert
        assertThat(stats.getTotal()).isZero();
        assertThat(stats.getSuccessful()).isZero();
        assertThat(stats.getFailed()).isZero();
        assertThat(stats.getSkipped()).isZero();
    }

    @Test
    void calculateStats_ShouldCalculateCorrectStatistics() {
        // Arrange
        List<UploadResult> results = Arrays.asList(
            new UploadResult(true, "asset1", "url1", null, "file1.jpg", 1024, UploadStatus.SUCCESS),
            new UploadResult(true, "asset2", "url2", null, "file2.jpg", 2048, UploadStatus.SUCCESS),
            new UploadResult(false, null, null, "Error", "file3.jpg", 512, UploadStatus.FAILED)
        );

        // Act
        UploadStats stats = uploadService.calculateStats(results, 1.5);

        // Assert
        assertThat(stats.getTotal()).isEqualTo(3);
        assertThat(stats.getSuccessful()).isEqualTo(2);
        assertThat(stats.getFailed()).isEqualTo(1);
        assertThat(stats.getSkipped()).isZero();
        assertThat(stats.getDuration()).isEqualTo(1.5);
    }
}