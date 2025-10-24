import { RetryOptions } from '../types';

export class RetryManager {
  private options: RetryOptions;

  constructor(options: Partial<RetryOptions> = {}) {
    this.options = {
      maxRetries: 3,
      baseDelay: 1000,
      maxDelay: 30000,
      backoffFactor: 2,
      ...options,
    };
  }

  async execute<T>(
    operation: () => Promise<T>,
    context: string = 'operation'
  ): Promise<T> {
    let lastError: Error;
    
    for (let attempt = 0; attempt <= this.options.maxRetries; attempt++) {
      try {
        return await operation();
      } catch (error) {
        lastError = error as Error;
        
        if (attempt === this.options.maxRetries) {
          throw lastError;
        }
        
        if (this.isRetryableError(error)) {
          const delay = this.calculateDelay(attempt);
          console.warn(
            `${context} failed (attempt ${attempt + 1}/${this.options.maxRetries + 1}): ${lastError.message}. Retrying in ${delay}ms...`
          );
          await this.sleep(delay);
        } else {
          throw lastError;
        }
      }
    }
    
    throw lastError!;
  }

  private isRetryableError(error: any): boolean {
    if (!error) return false;
    
    // Network errors
    if (error.code === 'ENOTFOUND' || error.code === 'ECONNRESET' || error.code === 'ETIMEDOUT') {
      return true;
    }
    
    // HTTP status codes that should be retried
    if (error.status) {
      const retryableStatuses = [408, 429, 500, 502, 503, 504];
      return retryableStatuses.includes(error.status);
    }
    
    // Rate limit errors
    if (error.message && error.message.toLowerCase().includes('rate limit')) {
      return true;
    }
    
    return false;
  }

  private calculateDelay(attempt: number): number {
    const delay = this.options.baseDelay * Math.pow(this.options.backoffFactor, attempt);
    return Math.min(delay, this.options.maxDelay);
  }

  private sleep(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }
}