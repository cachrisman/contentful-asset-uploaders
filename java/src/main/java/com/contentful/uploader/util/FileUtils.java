package com.contentful.uploader.util;

import com.contentful.uploader.model.FileInfo;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Stream;

public class FileUtils {
    
    public static List<FileInfo> discoverFiles(String directory, List<String> patterns) throws IOException {
        List<FileInfo> files = new ArrayList<>();
        Path directoryPath = Paths.get(directory);
        
        if (!Files.exists(directoryPath) || !Files.isDirectory(directoryPath)) {
            return files;
        }

        try (Stream<Path> paths = Files.walk(directoryPath)) {
            paths.filter(Files::isRegularFile)
                 .forEach(filePath -> {
                     try {
                         String relativePath = directoryPath.relativize(filePath).toString();
                         
                         // Apply pattern filtering if provided
                         if (patterns != null && !patterns.isEmpty()) {
                             boolean matches = patterns.stream()
                                 .anyMatch(pattern -> relativePath.contains(pattern) || 
                                          filePath.getFileName().toString().contains(pattern));
                             if (!matches) {
                                 return;
                             }
                         }

                         String mimeType = getMimeType(filePath.toString());
                         
                         files.add(new FileInfo(
                             filePath.toString(),
                             filePath.getFileName().toString(),
                             Files.size(filePath),
                             mimeType,
                             relativePath
                         ));
                     } catch (IOException e) {
                         // Skip files that can't be processed
                     }
                 });
        }

        return files;
    }

    public static boolean validateFile(String filePath) {
        try {
            File file = new File(filePath);
            return file.exists() && file.isFile() && file.length() > 0;
        } catch (Exception e) {
            return false;
        }
    }

    public static String getMimeType(String filePath) {
        try {
            return Files.probeContentType(Paths.get(filePath));
        } catch (IOException e) {
            return "application/octet-stream";
        }
    }

    public static String getFileExtension(String filePath) {
        String fileName = Paths.get(filePath).getFileName().toString();
        int lastDotIndex = fileName.lastIndexOf('.');
        return lastDotIndex > 0 ? fileName.substring(lastDotIndex).toLowerCase() : "";
    }

    public static boolean isImageFile(String filePath) {
        String[] imageExtensions = {".jpg", ".jpeg", ".png", ".gif", ".webp", ".svg", ".bmp", ".tiff"};
        String extension = getFileExtension(filePath);
        for (String ext : imageExtensions) {
            if (ext.equals(extension)) {
                return true;
            }
        }
        return false;
    }

    public static boolean isVideoFile(String filePath) {
        String[] videoExtensions = {".mp4", ".avi", ".mov", ".wmv", ".flv", ".webm", ".mkv"};
        String extension = getFileExtension(filePath);
        for (String ext : videoExtensions) {
            if (ext.equals(extension)) {
                return true;
            }
        }
        return false;
    }

    public static boolean isAudioFile(String filePath) {
        String[] audioExtensions = {".mp3", ".wav", ".flac", ".aac", ".ogg", ".m4a"};
        String extension = getFileExtension(filePath);
        for (String ext : audioExtensions) {
            if (ext.equals(extension)) {
                return true;
            }
        }
        return false;
    }
}