package com.contentful.uploader;

import org.junit.jupiter.api.Test;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class FileDiscoveryTest {
    @Test
    void discoversFiles() throws IOException {
        Path dir = Files.createTempDirectory("contentful-uploader");
        Path nested = Files.createDirectory(dir.resolve("nested"));
        Path hidden = Files.createDirectory(dir.resolve(".hidden"));
        Path fileA = Files.writeString(dir.resolve("a.txt"), "a");
        Path fileB = Files.writeString(nested.resolve("b.txt"), "b");
        Files.writeString(hidden.resolve("secret.txt"), "secret");

        List<Path> files = FileDiscovery.discover(dir.toString(), List.of());
        assertTrue(files.contains(fileA.toAbsolutePath()));
        assertTrue(files.contains(fileB.toAbsolutePath()));
        assertFalse(files.contains(hidden.resolve("secret.txt").toAbsolutePath()));
    }
}
