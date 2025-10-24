"""Tests for retry utility functions."""

import pytest
from unittest.mock import AsyncMock, Mock

from contentful_uploader.utils.retry_utils import RetryManager
from contentful_uploader.types import RetryOptions


class TestRetryManager:
    """Test cases for RetryManager."""
    
    @pytest.fixture
    def retry_manager(self):
        """Create test retry manager."""
        return RetryManager(RetryOptions(
            max_retries=2,
            base_delay=0.01,
            max_delay=0.1,
            backoff_factor=2
        ))
    
    @pytest.mark.asyncio
    async def test_execute_success_first_try(self, retry_manager):
        """Test successful execution on first try."""
        operation = Mock(return_value='success')
        
        result = await retry_manager.execute(operation)
        
        assert result == 'success'
        assert operation.call_count == 1
    
    @pytest.mark.asyncio
    async def test_execute_async_success_first_try(self, retry_manager):
        """Test successful async execution on first try."""
        operation = AsyncMock(return_value='success')
        
        result = await retry_manager.execute(operation)
        
        assert result == 'success'
        assert operation.call_count == 1
    
    @pytest.mark.asyncio
    async def test_execute_retry_on_retryable_error(self, retry_manager):
        """Test retry on retryable errors."""
        operation = Mock()
        operation.side_effect = [
            Exception('Rate limit exceeded'),
            Exception('Network error'),
            'success'
        ]
        
        result = await retry_manager.execute(operation)
        
        assert result == 'success'
        assert operation.call_count == 3
    
    @pytest.mark.asyncio
    async def test_execute_fail_after_max_retries(self, retry_manager):
        """Test failure after max retries."""
        operation = Mock()
        operation.side_effect = Exception('Rate limit exceeded')
        
        with pytest.raises(Exception, match='Rate limit exceeded'):
            await retry_manager.execute(operation)
        
        assert operation.call_count == 3  # 1 initial + 2 retries
    
    @pytest.mark.asyncio
    async def test_execute_no_retry_on_non_retryable_error(self, retry_manager):
        """Test no retry on non-retryable errors."""
        operation = Mock()
        operation.side_effect = Exception('Validation error')
        
        with pytest.raises(Exception, match='Validation error'):
            await retry_manager.execute(operation)
        
        assert operation.call_count == 1
    
    def test_is_retryable_error(self, retry_manager):
        """Test retryable error detection."""
        # Network errors
        assert retry_manager._is_retryable_error(Exception('ENOTFOUND error'))
        assert retry_manager._is_retryable_error(Exception('ECONNRESET error'))
        assert retry_manager._is_retryable_error(Exception('ETIMEDOUT error'))
        
        # Rate limit errors
        assert retry_manager._is_retryable_error(Exception('Rate limit exceeded'))
        assert retry_manager._is_retryable_error(Exception('rate limit error'))
        
        # HTTP status codes
        error_429 = Exception('HTTP 429')
        error_429.status_code = 429
        assert retry_manager._is_retryable_error(error_429)
        
        error_500 = Exception('HTTP 500')
        error_500.status_code = 500
        assert retry_manager._is_retryable_error(error_500)
        
        # Non-retryable errors
        assert not retry_manager._is_retryable_error(Exception('Validation error'))
        assert not retry_manager._is_retryable_error(Exception('Permission denied'))
    
    def test_calculate_delay(self, retry_manager):
        """Test delay calculation with exponential backoff."""
        # First attempt should have base delay
        delay1 = retry_manager._calculate_delay(0)
        assert delay1 >= retry_manager.options.base_delay
        
        # Second attempt should have increased delay
        delay2 = retry_manager._calculate_delay(1)
        assert delay2 > delay1
        
        # Delay should not exceed max delay
        delay3 = retry_manager._calculate_delay(10)
        assert delay3 <= retry_manager.options.max_delay