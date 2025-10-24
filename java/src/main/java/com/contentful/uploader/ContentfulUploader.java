package com.contentful.uploader;

import com.contentful.uploader.model.UploadOptions;
import com.contentful.uploader.service.UploadService;
import picocli.CommandLine;
import picocli.CommandLine.Command;
import picocli.CommandLine.Option;

import java.io.IOException;
import java.util.List;
import java.util.concurrent.Callable;

@Command(name = "contentful-upload", 
         description = "Upload assets to Contentful",
         mixinStandardHelpOptions = true,
         version = "1.0.0")
public class ContentfulUploader implements Callable<Integer> {

    @Option(names = {"-s", "--space"}, 
            description = "Contentful Space ID", 
            required = true)
    private String space;

    @Option(names = {"-e", "--env"}, 
            description = "Contentful Environment ID", 
            defaultValue = "master")
    private String environment = "master";

    @Option(names = {"-t", "--token"}, 
            description = "Contentful Management API Token", 
            required = true)
    private String token;

    @Option(names = {"-d", "--directory"}, 
            description = "Directory to upload files from")
    private String directory;

    @Option(names = {"-f", "--files"}, 
            description = "Specific files to upload",
            split = ",")
    private List<String> files;

    @Option(names = {"-c", "--concurrency"}, 
            description = "Number of concurrent uploads", 
            defaultValue = "5")
    private int concurrency = 5;

    @Option(names = {"--dry-run"}, 
            description = "Show what would be uploaded without actually uploading")
    private boolean dryRun = false;

    @Option(names = {"-v", "--verbose"}, 
            description = "Enable verbose output")
    private boolean verbose = false;

    @Option(names = {"--json"}, 
            description = "Output results in JSON format")
    private boolean jsonOutput = false;

    @Option(names = {"--publish"}, 
            description = "Publish assets after upload", 
            defaultValue = "true")
    private boolean publish = true;

    public static void main(String[] args) {
        int exitCode = new CommandLine(new ContentfulUploader()).execute(args);
        System.exit(exitCode);
    }

    @Override
    public Integer call() {
        try {
            // Check for environment variables if not provided via CLI
            String spaceId = space != null ? space : System.getenv("CONTENTFUL_SPACE_ID");
            String environmentId = environment != null ? environment : 
                (System.getenv("CONTENTFUL_ENV_ID") != null ? System.getenv("CONTENTFUL_ENV_ID") : "master");
            String accessToken = token != null ? token : System.getenv("CONTENTFUL_CMA_TOKEN");

            if (spaceId == null || accessToken == null) {
                System.err.println("Error: Missing required parameters");
                System.err.println("Please provide --space and --token, or set CONTENTFUL_SPACE_ID and CONTENTFUL_CMA_TOKEN environment variables");
                return 1;
            }

            if (directory == null && (files == null || files.isEmpty())) {
                System.err.println("Error: Either --directory or --files must be specified");
                return 1;
            }

            UploadOptions options = new UploadOptions(spaceId, environmentId, accessToken);
            options.setDirectory(directory);
            options.setFiles(files);
            options.setConcurrency(concurrency);
            options.setDryRun(dryRun);
            options.setVerbose(verbose);
            options.setJsonOutput(jsonOutput);
            options.setPublish(publish);

            UploadService uploadService = new UploadService(options);
            var stats = uploadService.upload();

            return stats.getFailed() > 0 ? 1 : 0;
        } catch (Exception e) {
            System.err.println("Upload failed: " + e.getMessage());
            e.printStackTrace();
            return 1;
        }
    }
}