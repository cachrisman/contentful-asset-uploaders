package com.contentful.uploader.model;

public class UploadResult {
    private boolean success;
    private String assetId;
    private String url;
    private String error;
    private String file = "";
    private long size = 0;
    private UploadStatus status = UploadStatus.FAILED;

    // Constructors
    public UploadResult() {}

    public UploadResult(boolean success, String assetId, String url, String error, 
                       String file, long size, UploadStatus status) {
        this.success = success;
        this.assetId = assetId;
        this.url = url;
        this.error = error;
        this.file = file;
        this.size = size;
        this.status = status;
    }

    // Getters and Setters
    public boolean isSuccess() {
        return success;
    }

    public void setSuccess(boolean success) {
        this.success = success;
    }

    public String getAssetId() {
        return assetId;
    }

    public void setAssetId(String assetId) {
        this.assetId = assetId;
    }

    public String getUrl() {
        return url;
    }

    public void setUrl(String url) {
        this.url = url;
    }

    public String getError() {
        return error;
    }

    public void setError(String error) {
        this.error = error;
    }

    public String getFile() {
        return file;
    }

    public void setFile(String file) {
        this.file = file;
    }

    public long getSize() {
        return size;
    }

    public void setSize(long size) {
        this.size = size;
    }

    public UploadStatus getStatus() {
        return status;
    }

    public void setStatus(UploadStatus status) {
        this.status = status;
    }
}

enum UploadStatus {
    SUCCESS,
    FAILED,
    SKIPPED
}