import { RetryManager } from '../utils/retryUtils';

describe('RetryManager', () => {
  let retryManager: RetryManager;

  beforeEach(() => {
    retryManager = new RetryManager({
      maxRetries: 2,
      baseDelay: 10,
      maxDelay: 100,
      backoffFactor: 2,
    });
  });

  it('should execute operation successfully on first try', async () => {
    const operation = jest.fn().mockResolvedValue('success');
    
    const result = await retryManager.execute(operation);
    
    expect(result).toBe('success');
    expect(operation).toHaveBeenCalledTimes(1);
  });

  it('should retry on retryable errors', async () => {
    const operation = jest.fn()
      .mockRejectedValueOnce(new Error('Rate limit exceeded'))
      .mockRejectedValueOnce(new Error('Network error'))
      .mockResolvedValue('success');
    
    const result = await retryManager.execute(operation);
    
    expect(result).toBe('success');
    expect(operation).toHaveBeenCalledTimes(3);
  });

  it('should fail after max retries', async () => {
    const operation = jest.fn().mockRejectedValue(new Error('Rate limit exceeded'));
    
    await expect(retryManager.execute(operation)).rejects.toThrow('Rate limit exceeded');
    expect(operation).toHaveBeenCalledTimes(3); // 1 initial + 2 retries
  });

  it('should not retry on non-retryable errors', async () => {
    const operation = jest.fn().mockRejectedValue(new Error('Validation error'));
    
    await expect(retryManager.execute(operation)).rejects.toThrow('Validation error');
    expect(operation).toHaveBeenCalledTimes(1);
  });

  it('should identify retryable errors correctly', async () => {
    const retryableErrors = [
      { code: 'ENOTFOUND' },
      { code: 'ECONNRESET' },
      { code: 'ETIMEDOUT' },
      { status: 429 },
      { status: 500 },
      { status: 502 },
      { status: 503 },
      { status: 504 },
      { message: 'Rate limit exceeded' },
    ];

    for (const error of retryableErrors) {
      const operation = jest.fn()
        .mockRejectedValueOnce(error)
        .mockResolvedValue('success');
      
      const result = await retryManager.execute(operation);
      expect(result).toBe('success');
      expect(operation).toHaveBeenCalledTimes(2);
    }
  });
});