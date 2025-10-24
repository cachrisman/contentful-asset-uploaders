export interface RetryOptions {
  retries: number;
  baseDelayMs?: number;
}

export async function withRetry<T>(
  fn: () => Promise<T>,
  options: RetryOptions,
): Promise<T> {
  const { retries, baseDelayMs = 500 } = options;

  let attempt = 0;
  // eslint-disable-next-line no-constant-condition
  while (true) {
    try {
      return await fn();
    } catch (error) {
      attempt += 1;
      if (attempt > retries) {
        throw error;
      }
      const delay = calculateDelay(baseDelayMs, attempt, error);
      await new Promise((resolve) => setTimeout(resolve, delay));
    }
  }
}

function calculateDelay(
  baseDelayMs: number,
  attempt: number,
  error: unknown,
): number {
  const jitter = Math.random() * baseDelayMs;
  let delay = baseDelayMs * 2 ** (attempt - 1) + jitter;
  const resetHeader = getRateLimitReset(error);
  if (resetHeader) {
    const resetDelay = resetHeader * 1000;
    delay = Math.max(delay, resetDelay);
  }
  return Math.min(delay, 30000);
}

function getRateLimitReset(error: unknown): number | undefined {
  if (typeof error === "object" && error !== null && "response" in error) {
    const response = (
      error as { response?: { headers?: Record<string, string> } }
    ).response;
    const reset = response?.headers?.["x-contentful-ratelimit-reset"];
    if (reset) {
      const parsed = parseInt(reset, 10);
      if (!Number.isNaN(parsed)) {
        return parsed;
      }
    }
  }
  return undefined;
}
