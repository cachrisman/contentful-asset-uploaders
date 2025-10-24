package com.contentful.uploader;

import picocli.CommandLine;

import java.util.concurrent.Callable;

@CommandLine.Command(name = "contentful-uploader", mixinStandardHelpOptions = true, description = "Upload assets to Contentful")
public class Main implements Callable<Integer> {
    @CommandLine.Option(names = "--space", description = "Contentful space ID")
    String space;

    @CommandLine.Option(names = "--env", description = "Environment ID")
    String environment;

    @CommandLine.Option(names = "--token", description = "CMA token")
    String token;

    @CommandLine.Option(names = "--dir", description = "Directory of files")
    String directory;

    @CommandLine.Option(names = "--files", description = "Comma-separated list of files")
    String files;

    @CommandLine.Option(names = "--concurrency", description = "Maximum concurrent uploads", defaultValue = "4")
    int concurrency;

    @CommandLine.Option(names = "--dry-run", description = "Dry run mode")
    boolean dryRun;

    @CommandLine.Option(names = "--verbose", description = "Verbose logging")
    boolean verbose;

    @CommandLine.Option(names = "--json", description = "Emit JSON output")
    boolean json;

    @CommandLine.Option(names = "--retries", description = "Retry attempts", defaultValue = "3")
    int retries;

    @Override
    public Integer call() throws Exception {
        AppConfig config = AppConfig.fromOptions(space, environment, token, directory, files, concurrency, dryRun, verbose, json, retries);
        AssetUploader uploader = new AssetUploader(config);
        UploadSummary summary = uploader.run();
        if (json) {
            System.out.println(new com.fasterxml.jackson.databind.ObjectMapper().writerWithDefaultPrettyPrinter().writeValueAsString(summary));
        } else {
            System.out.printf("Processed %d files%n", summary.total());
            System.out.printf("Succeeded: %d, Failed: %d%n", summary.succeeded(), summary.failed());
        }
        return summary.failed() > 0 ? 1 : 0;
    }

    public static void main(String[] args) {
        int exit = new CommandLine(new Main()).execute(args);
        System.exit(exit);
    }
}
