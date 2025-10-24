package com.contentful.uploader;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public final class FileDiscovery {
    private FileDiscovery() {}

    public static List<Path> discover(String directory, List<String> files) throws IOException {
        Set<Path> paths = new HashSet<>();
        for (String file : files) {
            paths.add(Paths.get(file).toAbsolutePath());
        }
        if (directory != null && !directory.isBlank()) {
            try (var stream = Files.walk(Paths.get(directory))) {
                stream.filter(Files::isRegularFile)
                        .filter(path -> !path.getFileName().toString().startsWith("."))
                        .filter(path -> !isHidden(path))
                        .forEach(path -> paths.add(path.toAbsolutePath()));
            }
        }
        List<Path> result = new ArrayList<>(paths);
        result.sort(Path::compareTo);
        return result;
    }

    private static boolean isHidden(Path path) {
        for (Path part : path) {
            String name = part.toString();
            if (name.startsWith(".") && name.length() > 1) {
                return true;
            }
        }
        return false;
    }
}
