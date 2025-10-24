namespace ContentfulUploader.Models;

public class UploadStats
{
    public int Total { get; set; }
    public int Successful { get; set; }
    public int Failed { get; set; }
    public int Skipped { get; set; }
    public double Duration { get; set; }
}