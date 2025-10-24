using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;

namespace ContentfulUploader.Utils;

public static class FileUtils
{
    public static async Task<List<FileInfo>> DiscoverFilesAsync(string directory, List<string>? patterns = null)
    {
        var files = new List<FileInfo>();
        
        if (!Directory.Exists(directory))
        {
            return files;
        }

        var searchOption = SearchOption.AllDirectories;
        var allFiles = Directory.GetFiles(directory, "*", searchOption);

        foreach (var filePath in allFiles)
        {
            var relativePath = Path.GetRelativePath(directory, filePath);
            
            // Apply pattern filtering if provided
            if (patterns != null && patterns.Count > 0)
            {
                if (!patterns.Any(pattern => relativePath.Contains(pattern) || Path.GetFileName(filePath).Contains(pattern)))
                {
                    continue;
                }
            }

            var fileInfo = new FileInfo
            {
                Path = filePath,
                Name = Path.GetFileName(filePath),
                Size = new FileInfo(filePath).Length,
                MimeType = GetMimeType(filePath),
                RelativePath = relativePath
            };

            files.Add(fileInfo);
        }

        return files;
    }

    public static bool ValidateFile(string filePath)
    {
        try
        {
            var fileInfo = new FileInfo(filePath);
            return fileInfo.Exists && fileInfo.Length > 0;
        }
        catch
        {
            return false;
        }
    }

    public static string GetMimeType(string filePath)
    {
        var extension = Path.GetExtension(filePath).ToLowerInvariant();
        
        return extension switch
        {
            ".jpg" or ".jpeg" => "image/jpeg",
            ".png" => "image/png",
            ".gif" => "image/gif",
            ".webp" => "image/webp",
            ".svg" => "image/svg+xml",
            ".bmp" => "image/bmp",
            ".tiff" => "image/tiff",
            ".mp4" => "video/mp4",
            ".avi" => "video/x-msvideo",
            ".mov" => "video/quicktime",
            ".wmv" => "video/x-ms-wmv",
            ".flv" => "video/x-flv",
            ".webm" => "video/webm",
            ".mkv" => "video/x-matroska",
            ".mp3" => "audio/mpeg",
            ".wav" => "audio/wav",
            ".flac" => "audio/flac",
            ".aac" => "audio/aac",
            ".ogg" => "audio/ogg",
            ".m4a" => "audio/mp4",
            _ => "application/octet-stream"
        };
    }

    public static string GetFileExtension(string filePath)
    {
        return Path.GetExtension(filePath).ToLowerInvariant();
    }

    public static bool IsImageFile(string filePath)
    {
        var imageExtensions = new[] { ".jpg", ".jpeg", ".png", ".gif", ".webp", ".svg", ".bmp", ".tiff" };
        return imageExtensions.Contains(GetFileExtension(filePath));
    }

    public static bool IsVideoFile(string filePath)
    {
        var videoExtensions = new[] { ".mp4", ".avi", ".mov", ".wmv", ".flv", ".webm", ".mkv" };
        return videoExtensions.Contains(GetFileExtension(filePath));
    }

    public static bool IsAudioFile(string filePath)
    {
        var audioExtensions = new[] { ".mp3", ".wav", ".flac", ".aac", ".ogg", ".m4a" };
        return audioExtensions.Contains(GetFileExtension(filePath));
    }
}