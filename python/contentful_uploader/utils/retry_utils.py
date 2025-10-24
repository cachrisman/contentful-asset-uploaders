"""Retry utility functions."""

import asyncio
import random
from typing import Any, Callable, Optional
from .types import RetryOptions


class RetryManager:
    """Manages retry logic with exponential backoff."""
    
    def __init__(self, options: Optional[RetryOptions] = None):
        """Initialize the retry manager."""
        self.options = options or RetryOptions()
    
    async def execute(
        self, 
        operation: Callable[[], Any], 
        context: str = "operation"
    ) -> Any:
        """Execute an operation with retry logic."""
        last_error: Optional[Exception] = None
        
        for attempt in range(self.options.max_retries + 1):
            try:
                if asyncio.iscoroutinefunction(operation):
                    return await operation()
                else:
                    return operation()
            except Exception as error:
                last_error = error
                
                if attempt == self.options.max_retries:
                    raise last_error
                
                if self._is_retryable_error(error):
                    delay = self._calculate_delay(attempt)
                    print(f"{context} failed (attempt {attempt + 1}/{self.options.max_retries + 1}): {last_error}. Retrying in {delay:.2f}s...")
                    await asyncio.sleep(delay)
                else:
                    raise last_error
        
        raise last_error
    
    def _is_retryable_error(self, error: Exception) -> bool:
        """Determine if an error should trigger a retry."""
        error_str = str(error).lower()
        
        # Network errors
        if any(code in error_str for code in ['enotfound', 'econnreset', 'etimedout']):
            return True
        
        # HTTP status codes that should be retried
        if hasattr(error, 'status_code'):
            retryable_statuses = [408, 429, 500, 502, 503, 504]
            return error.status_code in retryable_statuses
        
        # Rate limit errors
        if 'rate limit' in error_str:
            return True
        
        return False
    
    def _calculate_delay(self, attempt: int) -> float:
        """Calculate delay with exponential backoff and jitter."""
        delay = self.options.base_delay * (self.options.backoff_factor ** attempt)
        delay = min(delay, self.options.max_delay)
        
        # Add jitter to prevent thundering herd
        jitter = random.uniform(0.1, 0.3) * delay
        return delay + jitter