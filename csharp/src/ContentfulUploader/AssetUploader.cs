using System.Net.Http.Headers;
using System.Text.Json;

namespace ContentfulUploader;

public class AssetUploader
{
    private readonly AppConfig _config;
    private readonly HttpClient _httpClient;
    private readonly SemaphoreSlim _semaphore;

    public AssetUploader(AppConfig config)
    {
        _config = config;
        _httpClient = new HttpClient();
        _httpClient.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", config.Token);
        _semaphore = new SemaphoreSlim(config.Concurrency);
    }

    public async Task<UploadSummary> RunAsync()
    {
        var files = FileDiscovery.Discover(_config.Directory, _config.Files);
        if (files.Count == 0)
        {
            throw new InvalidOperationException("No files found to upload");
        }

        var results = new ConcurrentBag<UploadResult>();
        var tasks = files.Select(file => ProcessFileAsync(file, results));
        await Task.WhenAll(tasks);

        var succeeded = results.Count(r => string.IsNullOrEmpty(r.Error));
        return new UploadSummary(results.ToList(), results.Count, succeeded, results.Count - succeeded);
    }

    private async Task ProcessFileAsync(string file, ConcurrentBag<UploadResult> results)
    {
        await _semaphore.WaitAsync();
        try
        {
            if (_config.DryRun)
            {
                results.Add(new UploadResult(file, null, false, null));
                return;
            }

            var summary = await RetryPolicy.ExecuteAsync(async () => await UploadFileAsync(file), _config.Retries, CancellationToken.None);
            results.Add(summary);
        }
        catch (Exception ex)
        {
            results.Add(new UploadResult(file, null, false, ex.Message));
        }
        finally
        {
            _semaphore.Release();
        }
    }

    private async Task<UploadResult> UploadFileAsync(string file)
    {
        await using var stream = File.OpenRead(file);
        var uploadId = await CreateUploadAsync(stream);
        var assetId = await CreateAssetAsync(uploadId, Path.GetFileName(file));
        await ProcessAssetAsync(assetId);
        await PublishAssetAsync(assetId);
        return new UploadResult(file, assetId, true, null);
    }

    private async Task<string> CreateUploadAsync(Stream stream)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, $"https://upload.contentful.com/spaces/{_config.SpaceId}/uploads")
        {
            Content = new StreamContent(stream)
        };
        request.Content.Headers.ContentType = new MediaTypeHeaderValue("application/octet-stream");
        var response = await _httpClient.SendAsync(request);
        response.EnsureSuccessStatusCode();
        using var doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return doc.RootElement.GetProperty("sys").GetProperty("id").GetString()!;
    }

    private async Task<string> CreateAssetAsync(string uploadId, string fileName)
    {
        var payload = new
        {
            fields = new
            {
                title = new { @enUS = fileName },
                file = new
                {
                    @enUS = new
                    {
                        fileName,
                        contentType = ContentTypeHelper.GetContentType(fileName),
                        uploadFrom = new { sys = new { type = "Link", linkType = "Upload", id = uploadId } }
                    }
                }
            }
        };

        var json = JsonSerializer.Serialize(payload).Replace("@enUS", "en-US");
        var request = new HttpRequestMessage(HttpMethod.Post, $"https://api.contentful.com/spaces/{_config.SpaceId}/environments/{_config.EnvironmentId}/assets")
        {
            Content = new StringContent(json, Encoding.UTF8, "application/vnd.contentful.management.v1+json")
        };
        request.Content.Headers.ContentType = new MediaTypeHeaderValue("application/vnd.contentful.management.v1+json");
        var response = await _httpClient.SendAsync(request);
        response.EnsureSuccessStatusCode();
        using var doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return doc.RootElement.GetProperty("sys").GetProperty("id").GetString()!;
    }

    private async Task ProcessAssetAsync(string assetId)
    {
        var request = new HttpRequestMessage(HttpMethod.Put, $"https://api.contentful.com/spaces/{_config.SpaceId}/environments/{_config.EnvironmentId}/assets/{assetId}/files/en-US/process");
        var response = await _httpClient.SendAsync(request);
        response.EnsureSuccessStatusCode();
    }

    private async Task PublishAssetAsync(string assetId)
    {
        var getRequest = new HttpRequestMessage(HttpMethod.Get, $"https://api.contentful.com/spaces/{_config.SpaceId}/environments/{_config.EnvironmentId}/assets/{assetId}");
        var assetResponse = await _httpClient.SendAsync(getRequest);
        assetResponse.EnsureSuccessStatusCode();
        using var assetJson = JsonDocument.Parse(await assetResponse.Content.ReadAsStringAsync());
        var version = assetJson.RootElement.GetProperty("sys").GetProperty("version").GetInt32();

        var request = new HttpRequestMessage(HttpMethod.Put, $"https://api.contentful.com/spaces/{_config.SpaceId}/environments/{_config.EnvironmentId}/assets/{assetId}/published");
        request.Headers.Add("X-Contentful-Version", version.ToString());
        var response = await _httpClient.SendAsync(request);
        response.EnsureSuccessStatusCode();
    }
}

public record UploadResult(string File, string? AssetId, bool Published, string? Error);

public record UploadSummary(IReadOnlyList<UploadResult> Results, int Total, int Succeeded, int Failed);
