using System.Collections.Generic;

namespace ContentfulUploader.Models;

public class UploadOptions
{
    public string SpaceId { get; set; } = string.Empty;
    public string EnvironmentId { get; set; } = "master";
    public string AccessToken { get; set; } = string.Empty;
    public string? Directory { get; set; }
    public List<string> Files { get; set; } = new();
    public int Concurrency { get; set; } = 5;
    public bool DryRun { get; set; } = false;
    public bool Verbose { get; set; } = false;
    public bool JsonOutput { get; set; } = false;
    public bool Publish { get; set; } = true;
}