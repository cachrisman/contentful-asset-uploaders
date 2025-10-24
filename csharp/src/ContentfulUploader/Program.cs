using System.CommandLine;
using ContentfulUploader;

var rootCommand = new RootCommand("Upload assets to Contentful")
{
    new Option<string>("--space") { IsRequired = false, Description = "Contentful space ID" },
    new Option<string>("--env") { IsRequired = false, Description = "Environment ID" },
    new Option<string>("--token") { IsRequired = false, Description = "CMA token" },
    new Option<string?>("--dir", description: "Directory of files to upload"),
    new Option<string?>("--files", description: "Comma-separated list of files"),
    new Option<int>("--concurrency", () => 4, "Maximum concurrent uploads"),
    new Option<bool>("--dry-run", "Simulate uploads"),
    new Option<bool>("--verbose", "Verbose logging"),
    new Option<bool>("--json", "Emit JSON output"),
    new Option<int>("--retries", () => 3, "Retry attempts")
};

rootCommand.SetHandler(async (string? space, string? env, string? token, string? dir, string? files, int concurrency, bool dryRun, bool verbose, bool json, int retries) =>
{
    var config = AppConfig.FromOptions(space, env, token, dir, files, concurrency, dryRun, verbose, json, retries);
    var uploader = new AssetUploader(config);
    var summary = await uploader.RunAsync();
    if (json)
    {
        Console.WriteLine(System.Text.Json.JsonSerializer.Serialize(summary, new System.Text.Json.JsonSerializerOptions { WriteIndented = true }));
    }
    else
    {
        Console.WriteLine($"Processed {summary.Total} files");
        Console.WriteLine($"Succeeded: {summary.Succeeded}, Failed: {summary.Failed}");
    }

    if (summary.Failed > 0)
    {
        Environment.ExitCode = 1;
    }
},
    rootCommand.Children.GetByAlias("space") as Option<string>,
    rootCommand.Children.GetByAlias("env") as Option<string>,
    rootCommand.Children.GetByAlias("token") as Option<string>,
    rootCommand.Children.GetByAlias("dir") as Option<string?>,
    rootCommand.Children.GetByAlias("files") as Option<string?>,
    rootCommand.Children.GetByAlias("concurrency") as Option<int>,
    rootCommand.Children.GetByAlias("dry-run") as Option<bool>,
    rootCommand.Children.GetByAlias("verbose") as Option<bool>,
    rootCommand.Children.GetByAlias("json") as Option<bool>,
    rootCommand.Children.GetByAlias("retries") as Option<int>
);

await rootCommand.InvokeAsync(args);
