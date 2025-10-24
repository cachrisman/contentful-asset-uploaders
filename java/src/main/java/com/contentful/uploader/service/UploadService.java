package com.contentful.uploader.service;

import com.contentful.uploader.model.FileInfo;
import com.contentful.uploader.model.UploadOptions;
import com.contentful.uploader.model.UploadResult;
import com.contentful.uploader.model.UploadStats;
import com.contentful.uploader.model.UploadStatus;
import com.contentful.uploader.util.FileUtils;
import com.contentful.uploader.util.RetryUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.stream.Collectors;

public class UploadService {
    private static final Logger logger = LoggerFactory.getLogger(UploadService.class);
    
    private final UploadOptions options;
    private final RetryUtils retryUtils;
    private final ContentfulService contentfulService;

    public UploadService(UploadOptions options) {
        this.options = options;
        this.retryUtils = new RetryUtils();
        this.contentfulService = new ContentfulService(
            options.getSpaceId(), 
            options.getEnvironmentId(), 
            options.getAccessToken()
        );
    }

    public UploadStats upload() throws IOException {
        long startTime = System.currentTimeMillis();
        List<FileInfo> files = discoverFiles();

        if (files.isEmpty()) {
            logger.info("No files found to upload.");
            return new UploadStats(0, 0, 0, 0, 0.0);
        }

        logger.info("Found {} files to upload.", files.size());

        if (options.isDryRun()) {
            logger.info("Dry run mode - files that would be uploaded:");
            files.forEach(file -> logger.info("  - {} ({} bytes, {})", 
                file.getRelativePath(), file.getSize(), file.getMimeType()));
            return new UploadStats(files.size(), 0, 0, files.size(), 
                (System.currentTimeMillis() - startTime) / 1000.0);
        }

        // Upload files with concurrency control
        List<UploadResult> results = uploadFilesConcurrently(files);
        UploadStats stats = calculateStats(results, (System.currentTimeMillis() - startTime) / 1000.0);
        printResults(results, stats);

        return stats;
    }

    private List<FileInfo> discoverFiles() throws IOException {
        if (options.getFiles() != null && !options.getFiles().isEmpty()) {
            List<FileInfo> files = new ArrayList<>();

            for (String filePath : options.getFiles()) {
                if (FileUtils.validateFile(filePath)) {
                    Path path = Paths.get(filePath);
                    String mimeType = FileUtils.getMimeType(filePath);

                    files.add(new FileInfo(
                        filePath,
                        path.getFileName().toString(),
                        Files.size(path),
                        mimeType,
                        path.getFileName().toString()
                    ));
                } else {
                    logger.warn("File not found or invalid: {}", filePath);
                }
            }

            return files;
        }

        if (options.getDirectory() != null) {
            return FileUtils.discoverFiles(options.getDirectory(), null);
        }

        throw new IllegalArgumentException("Either directory or files must be specified");
    }

    private List<UploadResult> uploadFilesConcurrently(List<FileInfo> files) {
        ExecutorService executor = Executors.newFixedThreadPool(options.getConcurrency());
        
        try {
            List<CompletableFuture<UploadResult>> futures = files.stream()
                .map(file -> CompletableFuture.supplyAsync(() -> uploadFile(file), executor))
                .collect(Collectors.toList());

            return futures.stream()
                .map(CompletableFuture::join)
                .collect(Collectors.toList());
        } finally {
            executor.shutdown();
            try {
                if (!executor.awaitTermination(60, TimeUnit.SECONDS)) {
                    executor.shutdownNow();
                }
            } catch (InterruptedException e) {
                executor.shutdownNow();
                Thread.currentThread().interrupt();
            }
        }
    }

    private UploadResult uploadFile(FileInfo file) {
        try {
            return retryUtils.execute(
                () -> contentfulService.uploadFile(file, options.isPublish()),
                "Upload " + file.getRelativePath()
            );
        } catch (Exception error) {
            String errorMessage = error.getMessage();

            if (options.isVerbose()) {
                logger.error("✗ Failed: {} - {}", file.getRelativePath(), errorMessage);
            }

            return new UploadResult(
                false,
                null,
                null,
                errorMessage,
                file.getPath(),
                file.getSize(),
                UploadStatus.FAILED
            );
        }
    }

    private UploadStats calculateStats(List<UploadResult> results, double duration) {
        int successful = (int) results.stream().filter(UploadResult::isSuccess).count();
        int failed = (int) results.stream().filter(r -> !r.isSuccess()).count();
        int skipped = (int) results.stream().filter(r -> r.getStatus() == UploadStatus.SKIPPED).count();

        return new UploadStats(results.size(), successful, failed, skipped, duration);
    }

    private void printResults(List<UploadResult> results, UploadStats stats) {
        if (options.isJsonOutput()) {
            // JSON output would be implemented here
            System.out.println("JSON output not implemented in this example");
            return;
        }

        System.out.println("\n=== Upload Results ===");
        System.out.println("Total: " + stats.getTotal());
        System.out.println("Successful: " + stats.getSuccessful());
        System.out.println("Failed: " + stats.getFailed());
        System.out.println("Skipped: " + stats.getSkipped());
        System.out.printf("Duration: %.2fs%n", stats.getDuration());

        if (stats.getFailed() > 0) {
            System.out.println("\nFailed uploads:");
            results.stream()
                .filter(r -> !r.isSuccess())
                .forEach(r -> System.out.println("  - " + r.getFile() + ": " + r.getError()));
        }
    }
}