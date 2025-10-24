namespace ContentfulUploader;

public static class RetryPolicy
{
    public static async Task<T> ExecuteAsync<T>(Func<Task<T>> action, int retries, CancellationToken cancellationToken)
    {
        var attempt = 0;
        while (true)
        {
            try
            {
                return await action();
            }
            catch (Exception ex) when (attempt < retries && !cancellationToken.IsCancellationRequested)
            {
                attempt++;
                var delay = Math.Min(30000, (int)(500 * Math.Pow(2, attempt - 1)) + Random.Shared.Next(0, 500));
                await Task.Delay(delay, cancellationToken);
            }
        }
    }
}
