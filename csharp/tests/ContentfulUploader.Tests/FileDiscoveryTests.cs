using ContentfulUploader;
using Xunit;

public class FileDiscoveryTests
{
    [Fact]
    public void DiscoversFiles()
    {
        var tempDir = Directory.CreateTempSubdirectory();
        var nested = Directory.CreateDirectory(Path.Combine(tempDir.FullName, "nested"));
        var hidden = Directory.CreateDirectory(Path.Combine(tempDir.FullName, ".hidden"));
        var fileA = Path.Combine(tempDir.FullName, "a.txt");
        var fileB = Path.Combine(nested.FullName, "b.txt");
        File.WriteAllText(fileA, "a");
        File.WriteAllText(fileB, "b");
        File.WriteAllText(Path.Combine(hidden.FullName, "c.txt"), "c");

        var files = FileDiscovery.Discover(tempDir.FullName, Array.Empty<string>());
        Assert.Contains(Path.GetFullPath(fileA), files);
        Assert.Contains(Path.GetFullPath(fileB), files);
        Assert.DoesNotContain(Path.Combine(hidden.FullName, "c.txt"), files);
    }
}
