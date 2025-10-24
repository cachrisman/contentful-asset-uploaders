using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CommandLine;
using ContentfulUploader.Models;
using ContentfulUploader.Services;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace ContentfulUploader;

public class Program
{
    public static async Task<int> Main(string[] args)
    {
        var configuration = new ConfigurationBuilder()
            .AddEnvironmentVariables()
            .Build();

        var services = new ServiceCollection()
            .AddLogging(builder => builder.AddConsole())
            .BuildServiceProvider();

        var logger = services.GetRequiredService<ILogger<Program>>();

        return await Parser.Default.ParseArguments<CommandLineOptions>(args)
            .MapResult(
                async options => await RunUploadAsync(options, configuration, logger),
                errors => Task.FromResult(1)
            );
    }

    private static async Task<int> RunUploadAsync(CommandLineOptions options, IConfiguration configuration, ILogger logger)
    {
        try
        {
            // Check for environment variables if not provided via CLI
            var spaceId = options.Space ?? configuration["CONTENTFUL_SPACE_ID"];
            var environmentId = options.Environment ?? configuration["CONTENTFUL_ENV_ID"] ?? "master";
            var accessToken = options.Token ?? configuration["CONTENTFUL_CMA_TOKEN"];

            if (string.IsNullOrEmpty(spaceId) || string.IsNullOrEmpty(accessToken))
            {
                logger.LogError("Error: Missing required parameters");
                logger.LogError("Please provide --space and --token, or set CONTENTFUL_SPACE_ID and CONTENTFUL_CMA_TOKEN environment variables");
                return 1;
            }

            if (string.IsNullOrEmpty(options.Directory) && (!options.Files?.Any() ?? true))
            {
                logger.LogError("Error: Either --directory or --files must be specified");
                return 1;
            }

            var uploadOptions = new UploadOptions
            {
                SpaceId = spaceId,
                EnvironmentId = environmentId,
                AccessToken = accessToken,
                Directory = options.Directory,
                Files = options.Files?.ToList() ?? new List<string>(),
                Concurrency = options.Concurrency,
                DryRun = options.DryRun,
                Verbose = options.Verbose,
                JsonOutput = options.Json,
                Publish = options.Publish
            };

            var uploadService = new UploadService(uploadOptions, logger);
            var stats = await uploadService.UploadAsync();

            return stats.Failed > 0 ? 1 : 0;
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Upload failed: {Message}", ex.Message);
            return 1;
        }
    }
}

public class CommandLineOptions
{
    [Option('s', "space", Required = false, HelpText = "Contentful Space ID")]
    public string? Space { get; set; }

    [Option('e', "env", Required = false, Default = "master", HelpText = "Contentful Environment ID")]
    public string? Environment { get; set; }

    [Option('t', "token", Required = false, HelpText = "Contentful Management API Token")]
    public string? Token { get; set; }

    [Option('d', "directory", Required = false, HelpText = "Directory to upload files from")]
    public string? Directory { get; set; }

    [Option('f', "files", Required = false, HelpText = "Specific files to upload")]
    public IEnumerable<string>? Files { get; set; }

    [Option('c', "concurrency", Required = false, Default = 5, HelpText = "Number of concurrent uploads")]
    public int Concurrency { get; set; }

    [Option("dry-run", Required = false, HelpText = "Show what would be uploaded without actually uploading")]
    public bool DryRun { get; set; }

    [Option('v', "verbose", Required = false, HelpText = "Enable verbose output")]
    public bool Verbose { get; set; }

    [Option("json", Required = false, HelpText = "Output results in JSON format")]
    public bool Json { get; set; }

    [Option("publish", Required = false, Default = true, HelpText = "Publish assets after upload")]
    public bool Publish { get; set; }
}