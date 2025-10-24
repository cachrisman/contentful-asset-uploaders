using ContentfulUploader;
using Xunit;

public class ConfigTests
{
    [Fact]
    public void ParsesOptions()
    {
        var config = AppConfig.FromOptions("space", "env", "token", null, "a.txt,b.txt", 2, false, false, false, 1);
        Assert.Equal(2, config.Files.Count);
    }
}
