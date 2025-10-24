namespace ContentfulUploader;

public record AppConfig(
    string SpaceId,
    string EnvironmentId,
    string Token,
    string? Directory,
    IReadOnlyList<string> Files,
    int Concurrency,
    bool DryRun,
    bool Verbose,
    bool Json,
    int Retries)
{
    public static AppConfig FromOptions(string? space, string? env, string? token, string? dir, string? files, int concurrency, bool dryRun, bool verbose, bool json, int retries)
    {
        space ??= Environment.GetEnvironmentVariable("CONTENTFUL_SPACE_ID") ?? string.Empty;
        env ??= Environment.GetEnvironmentVariable("CONTENTFUL_ENV_ID") ?? string.Empty;
        token ??= Environment.GetEnvironmentVariable("CONTENTFUL_CMA_TOKEN") ?? string.Empty;
        var list = string.IsNullOrWhiteSpace(files)
            ? new List<string>()
            : files!.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries).ToList();

        if (string.IsNullOrWhiteSpace(space) || string.IsNullOrWhiteSpace(env) || string.IsNullOrWhiteSpace(token))
        {
            throw new ArgumentException("Missing required configuration values");
        }

        if (string.IsNullOrWhiteSpace(dir) && list.Count == 0)
        {
            throw new ArgumentException("Provide either --dir or --files");
        }

        return new AppConfig(space, env, token, dir, list, concurrency, dryRun, verbose, json, retries);
    }
}
