using ContentfulUploader;
using Xunit;

public class UploaderTests
{
    [Fact]
    public async Task DryRunReturnsSummary()
    {
        var tempDir = Directory.CreateTempSubdirectory();
        var file = Path.Combine(tempDir.FullName, "a.txt");
        await File.WriteAllTextAsync(file, "data");

        var config = new AppConfig("space", "env", "token", tempDir.FullName, Array.Empty<string>(), 2, true, false, false, 1);
        var uploader = new AssetUploader(config);
        var summary = await uploader.RunAsync();
        Assert.Equal(1, summary.Total);
        Assert.Equal(0, summary.Failed);
    }
}
