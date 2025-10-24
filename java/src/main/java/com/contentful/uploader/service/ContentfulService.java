package com.contentful.uploader.service;

import com.contentful.java.cma.CMAClient;
import com.contentful.java.cma.model.CMAAsset;
import com.contentful.java.cma.model.CMASpace;
import com.contentful.uploader.model.FileInfo;
import com.contentful.uploader.model.UploadResult;
import com.contentful.uploader.model.UploadStatus;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.util.HashMap;
import java.util.Map;

public class ContentfulService {
    private final String spaceId;
    private final String environmentId;
    private final String accessToken;

    public ContentfulService(String spaceId, String environmentId, String accessToken) {
        this.spaceId = spaceId;
        this.environmentId = environmentId;
        this.accessToken = accessToken;
    }

    public UploadResult uploadFile(FileInfo file, boolean publish) {
        try {
            CMAClient client = new CMAClient.Builder()
                    .setAccessToken(accessToken)
                    .build();

            CMASpace space = client.spaces().fetchOne(spaceId);
            
            // Read file content
            byte[] fileContent = Files.readAllBytes(Paths.get(file.getPath()));

            // Create upload
            CMAAsset upload = client.uploads().create(fileContent);

            // Create asset
            CMAAsset asset = new CMAAsset();
            asset.setSpaceId(spaceId);
            asset.setEnvironmentId(environmentId);
            
            // Set asset fields
            Map<String, Object> titleField = new HashMap<>();
            titleField.put(environmentId, file.getName());
            asset.setTitle(titleField);

            Map<String, Object> fileField = new HashMap<>();
            Map<String, Object> fileDetails = new HashMap<>();
            fileDetails.put("fileName", file.getName());
            fileDetails.put("contentType", file.getMimeType());
            fileDetails.put("uploadFrom", Map.of(
                "sys", Map.of(
                    "type", "Link",
                    "linkType", "Upload",
                    "id", upload.getId()
                )
            ));
            fileField.put(environmentId, fileDetails);
            asset.setFile(fileField);

            // Create the asset
            CMAAsset createdAsset = client.assets().create(asset);

            // Process and publish asset
            CMAAsset processedAsset = client.assets().process(createdAsset.getId());
            CMAAsset publishedAsset = publish ? client.assets().publish(processedAsset.getId()) : processedAsset;

            return new UploadResult(
                true,
                publishedAsset.getId(),
                getAssetUrl(publishedAsset),
                null,
                file.getPath(),
                file.getSize(),
                UploadStatus.SUCCESS
            );

        } catch (Exception e) {
            return new UploadResult(
                false,
                null,
                null,
                e.getMessage(),
                file.getPath(),
                file.getSize(),
                UploadStatus.FAILED
            );
        }
    }

    private String getAssetUrl(CMAAsset asset) {
        try {
            // Extract URL from asset file field
            Map<String, Object> fileField = asset.getFile();
            if (fileField != null && fileField.containsKey(environmentId)) {
                Map<String, Object> fileDetails = (Map<String, Object>) fileField.get(environmentId);
                if (fileDetails != null && fileDetails.containsKey("url")) {
                    return (String) fileDetails.get("url");
                }
            }
        } catch (Exception e) {
            // Return null if URL extraction fails
        }
        return null;
    }
}