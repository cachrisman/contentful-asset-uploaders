using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Threading.Tasks;
using ContentfulUploader.Models;
using ContentfulUploader.Utils;
using Microsoft.Extensions.Logging;

namespace ContentfulUploader.Services;

public class UploadService
{
    private readonly UploadOptions _options;
    private readonly RetryUtils _retryUtils;
    private readonly ContentfulService _contentfulService;
    private readonly ILogger<UploadService> _logger;

    public UploadService(UploadOptions options, ILogger<UploadService> logger)
    {
        _options = options;
        _retryUtils = new RetryUtils();
        _contentfulService = new ContentfulService(options.SpaceId, options.EnvironmentId, options.AccessToken);
        _logger = logger;
    }

    public async Task<UploadStats> UploadAsync()
    {
        var stopwatch = Stopwatch.StartNew();
        var files = await DiscoverFilesAsync();

        if (files.Count == 0)
        {
            _logger.LogInformation("No files found to upload.");
            return new UploadStats
            {
                Total = 0,
                Successful = 0,
                Failed = 0,
                Skipped = 0,
                Duration = 0.0
            };
        }

        _logger.LogInformation("Found {FileCount} files to upload.", files.Count);

        if (_options.DryRun)
        {
            _logger.LogInformation("Dry run mode - files that would be uploaded:");
            foreach (var file in files)
            {
                _logger.LogInformation("  - {FilePath} ({FileSize} bytes, {MimeType})", 
                    file.RelativePath, file.Size, file.MimeType);
            }
            return new UploadStats
            {
                Total = files.Count,
                Successful = 0,
                Failed = 0,
                Skipped = files.Count,
                Duration = stopwatch.Elapsed.TotalSeconds
            };
        }

        // Upload files with concurrency control
        var results = await UploadFilesConcurrentlyAsync(files);
        var stats = CalculateStats(results, stopwatch.Elapsed.TotalSeconds);
        PrintResults(results, stats);

        return stats;
    }

    private async Task<List<FileInfo>> DiscoverFilesAsync()
    {
        if (_options.Files.Any())
        {
            var files = new List<FileInfo>();

            foreach (var filePath in _options.Files)
            {
                if (FileUtils.ValidateFile(filePath))
                {
                    var fileInfo = new FileInfo
                    {
                        Path = filePath,
                        Name = System.IO.Path.GetFileName(filePath),
                        Size = new System.IO.FileInfo(filePath).Length,
                        MimeType = FileUtils.GetMimeType(filePath),
                        RelativePath = System.IO.Path.GetFileName(filePath)
                    };

                    files.Add(fileInfo);
                }
                else
                {
                    _logger.LogWarning("File not found or invalid: {FilePath}", filePath);
                }
            }

            return files;
        }

        if (!string.IsNullOrEmpty(_options.Directory))
        {
            return await FileUtils.DiscoverFilesAsync(_options.Directory);
        }

        throw new ArgumentException("Either directory or files must be specified");
    }

    private async Task<List<UploadResult>> UploadFilesConcurrentlyAsync(List<FileInfo> files)
    {
        var semaphore = new SemaphoreSlim(_options.Concurrency, _options.Concurrency);
        var tasks = files.Select(async file =>
        {
            await semaphore.WaitAsync();
            try
            {
                return await UploadFileAsync(file);
            }
            finally
            {
                semaphore.Release();
            }
        });

        return (await Task.WhenAll(tasks)).ToList();
    }

    private async Task<UploadResult> UploadFileAsync(FileInfo file)
    {
        try
        {
            return await _retryUtils.ExecuteAsync(
                () => _contentfulService.UploadFileAsync(file, _options.Publish),
                $"Upload {file.RelativePath}"
            );
        }
        catch (Exception error)
        {
            var errorMessage = error.Message;

            if (_options.Verbose)
            {
                _logger.LogError("✗ Failed: {FilePath} - {Error}", file.RelativePath, errorMessage);
            }

            return new UploadResult
            {
                Success = false,
                Error = errorMessage,
                File = file.Path,
                Size = file.Size,
                Status = UploadStatus.Failed
            };
        }
    }

    private static UploadStats CalculateStats(List<UploadResult> results, double duration)
    {
        var successful = results.Count(r => r.Success);
        var failed = results.Count(r => !r.Success);
        var skipped = results.Count(r => r.Status == UploadStatus.Skipped);

        return new UploadStats
        {
            Total = results.Count,
            Successful = successful,
            Failed = failed,
            Skipped = skipped,
            Duration = duration
        };
    }

    private void PrintResults(List<UploadResult> results, UploadStats stats)
    {
        if (_options.JsonOutput)
        {
            var output = new
            {
                stats = new
                {
                    total = stats.Total,
                    successful = stats.Successful,
                    failed = stats.Failed,
                    skipped = stats.Skipped,
                    duration = stats.Duration
                },
                results = results.Select(r => new
                {
                    success = r.Success,
                    asset_id = r.AssetId,
                    url = r.Url,
                    file = r.File,
                    size = r.Size,
                    error = r.Error
                })
            };

            Console.WriteLine(System.Text.Json.JsonSerializer.Serialize(output, new System.Text.Json.JsonSerializerOptions
            {
                WriteIndented = true
            }));
            return;
        }

        Console.WriteLine("\n=== Upload Results ===");
        Console.WriteLine($"Total: {stats.Total}");
        Console.WriteLine($"Successful: {stats.Successful}");
        Console.WriteLine($"Failed: {stats.Failed}");
        Console.WriteLine($"Skipped: {stats.Skipped}");
        Console.WriteLine($"Duration: {stats.Duration:F2}s");

        if (stats.Failed > 0)
        {
            Console.WriteLine("\nFailed uploads:");
            foreach (var result in results.Where(r => !r.Success))
            {
                Console.WriteLine($"  - {result.File}: {result.Error}");
            }
        }
    }
}