package com.contentful.uploader;

import com.contentful.java.cma.CMAAsset;
import com.contentful.java.cma.CMAClient;
import com.contentful.java.cma.CMAUpload;
import com.contentful.java.cma.ModuleAssets;
import com.contentful.java.cma.ModuleUploads;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

public class AssetUploader {
    private final AppConfig config;

    public AssetUploader(AppConfig config) {
        this.config = config;
    }

    public UploadSummary run() throws Exception {
        List<Path> files = FileDiscovery.discover(config.directory(), config.files());
        if (files.isEmpty()) {
            throw new IllegalStateException("No files found to upload");
        }

        List<UploadResult> results = new ArrayList<>();
        if (config.dryRun()) {
            for (Path file : files) {
                results.add(new UploadResult(file.toString(), null, false, null));
            }
            return UploadSummary.fromResults(results);
        }

        CMAClient client = new CMAClient.Builder()
                .setAccessToken(config.token())
                .build();
        ModuleUploads uploads = client.uploads();
        ModuleAssets assets = client.assets();

        ExecutorService executor = Executors.newFixedThreadPool(config.concurrency());
        List<Future<UploadResult>> futures = new ArrayList<>();
        for (Path file : files) {
            futures.add(executor.submit(() -> uploadFile(uploads, assets, file)));
        }
        executor.shutdown();
        for (Future<UploadResult> future : futures) {
            try {
                results.add(future.get());
            } catch (Exception ex) {
                results.add(new UploadResult("unknown", null, false, ex.getMessage()));
            }
        }
        return UploadSummary.fromResults(results);
    }

    private UploadResult uploadFile(ModuleUploads uploads, ModuleAssets assets, Path file) throws Exception {
        return Retry.execute(() -> {
            try (FileInputStream input = new FileInputStream(file.toFile())) {
                CMAUpload upload = uploads.create(config.spaceId(), input);
                CMAAsset asset = new CMAAsset();
                asset.getFields().setTitle("en-US", file.getFileName().toString());
                asset.getFields().setFile("en-US", new CMAAsset.File()
                        .setFileName(file.getFileName().toString())
                        .setContentType(ContentTypeHelper.guess(file.getFileName().toString()))
                        .setUploadFrom(upload));
                asset = assets.create(config.spaceId(), config.environmentId(), asset);
                assets.process(config.spaceId(), config.environmentId(), asset, "en-US");
                assets.publish(config.spaceId(), config.environmentId(), asset);
                return new UploadResult(file.toString(), asset.getId(), true, null);
            } catch (IOException ex) {
                throw new RuntimeException(ex);
            }
        }, config.retries());
    }
}
