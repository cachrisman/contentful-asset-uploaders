namespace ContentfulUploader.Models;

public class UploadResult
{
    public bool Success { get; set; }
    public string? AssetId { get; set; }
    public string? Url { get; set; }
    public string? Error { get; set; }
    public string File { get; set; } = string.Empty;
    public long Size { get; set; }
    public UploadStatus Status { get; set; } = UploadStatus.Failed;
}

public enum UploadStatus
{
    Success,
    Failed,
    Skipped
}