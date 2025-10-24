package com.contentful.uploader.model;

public class FileInfo {
    private String path;
    private String name;
    private long size;
    private String mimeType;
    private String relativePath;

    // Constructors
    public FileInfo() {}

    public FileInfo(String path, String name, long size, String mimeType, String relativePath) {
        this.path = path;
        this.name = name;
        this.size = size;
        this.mimeType = mimeType;
        this.relativePath = relativePath;
    }

    // Getters and Setters
    public String getPath() {
        return path;
    }

    public void setPath(String path) {
        this.path = path;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public long getSize() {
        return size;
    }

    public void setSize(long size) {
        this.size = size;
    }

    public String getMimeType() {
        return mimeType;
    }

    public void setMimeType(String mimeType) {
        this.mimeType = mimeType;
    }

    public String getRelativePath() {
        return relativePath;
    }

    public void setRelativePath(String relativePath) {
        this.relativePath = relativePath;
    }
}