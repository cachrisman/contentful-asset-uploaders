package com.contentful.uploader;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.Optional;

public record AppConfig(
        String spaceId,
        String environmentId,
        String token,
        String directory,
        List<String> files,
        int concurrency,
        boolean dryRun,
        boolean verbose,
        boolean json,
        int retries
) {
    public static AppConfig fromOptions(String space, String environment, String token, String directory, String files,
                                        int concurrency, boolean dryRun, boolean verbose, boolean json, int retries) {
        String resolvedSpace = Optional.ofNullable(space).orElse(System.getenv("CONTENTFUL_SPACE_ID"));
        String resolvedEnv = Optional.ofNullable(environment).orElse(System.getenv("CONTENTFUL_ENV_ID"));
        String resolvedToken = Optional.ofNullable(token).orElse(System.getenv("CONTENTFUL_CMA_TOKEN"));
        if (resolvedSpace == null || resolvedSpace.isBlank()) {
            throw new IllegalArgumentException("Missing space ID");
        }
        if (resolvedEnv == null || resolvedEnv.isBlank()) {
            throw new IllegalArgumentException("Missing environment ID");
        }
        if (resolvedToken == null || resolvedToken.isBlank()) {
            throw new IllegalArgumentException("Missing CMA token");
        }
        List<String> resolvedFiles = new ArrayList<>();
        if (files != null && !files.isBlank()) {
            resolvedFiles.addAll(Arrays.stream(files.split(","))
                    .map(String::trim)
                    .filter(s -> !s.isBlank())
                    .toList());
        }
        if ((directory == null || directory.isBlank()) && resolvedFiles.isEmpty()) {
            throw new IllegalArgumentException("Provide either --dir or --files");
        }
        return new AppConfig(resolvedSpace, resolvedEnv, resolvedToken, directory, Collections.unmodifiableList(resolvedFiles), concurrency, dryRun, verbose, json, retries);
    }
}
