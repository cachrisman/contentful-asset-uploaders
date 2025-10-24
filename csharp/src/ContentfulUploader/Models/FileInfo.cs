namespace ContentfulUploader.Models;

public class FileInfo
{
    public string Path { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public long Size { get; set; }
    public string MimeType { get; set; } = string.Empty;
    public string RelativePath { get; set; } = string.Empty;
}