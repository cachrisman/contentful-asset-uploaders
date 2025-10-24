package com.contentful.uploader;

import java.util.List;

public record UploadSummary(List<UploadResult> results, int total, int succeeded, int failed) {
    public static UploadSummary fromResults(List<UploadResult> results) {
        int succeeded = (int) results.stream().filter(r -> r.error() == null).count();
        return new UploadSummary(results, results.size(), succeeded, results.size() - succeeded);
    }
}
