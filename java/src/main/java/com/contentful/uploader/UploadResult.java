package com.contentful.uploader;

public record UploadResult(String file, String assetId, boolean published, String error) {}
