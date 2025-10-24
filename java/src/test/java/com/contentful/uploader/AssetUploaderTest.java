package com.contentful.uploader;

import org.junit.jupiter.api.Test;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class AssetUploaderTest {
    @Test
    void dryRun() throws Exception {
        Path dir = Files.createTempDirectory("contentful-uploader");
        Files.writeString(dir.resolve("a.txt"), "a");
        AppConfig config = new AppConfig("space", "env", "token", dir.toString(), List.of(), 2, true, false, false, 1);
        AssetUploader uploader = new AssetUploader(config);
        UploadSummary summary = uploader.run();
        assertEquals(1, summary.total());
        assertEquals(0, summary.failed());
    }
}
