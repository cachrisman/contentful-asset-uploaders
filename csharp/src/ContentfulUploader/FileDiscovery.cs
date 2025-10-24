namespace ContentfulUploader;

public static class FileDiscovery
{
    public static IReadOnlyList<string> Discover(string? directory, IEnumerable<string> files)
    {
        var result = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        foreach (var file in files)
        {
            if (!string.IsNullOrWhiteSpace(file))
            {
                result.Add(Path.GetFullPath(file));
            }
        }

        if (!string.IsNullOrWhiteSpace(directory))
        {
            foreach (var file in Directory.EnumerateFiles(directory!, "*", SearchOption.AllDirectories))
            {
                var name = Path.GetFileName(file);
                if (name.StartsWith('.'))
                {
                    continue;
                }

                if (IsHidden(file))
                {
                    continue;
                }

                result.Add(Path.GetFullPath(file));
            }
        }

        return result.OrderBy(x => x).ToList();
    }

    private static bool IsHidden(string file)
    {
        var parts = file.Split(new[] { Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar }, StringSplitOptions.RemoveEmptyEntries);
        return parts.Any(part => part.StartsWith('.') && part.Length > 1);
    }
}
