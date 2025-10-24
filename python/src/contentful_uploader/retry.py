"""Retry helper with exponential backoff."""

from __future__ import annotations

import random
import time
from typing import Callable, TypeVar

T = TypeVar("T")


def with_retry(func: Callable[[], T], retries: int, base_delay: float = 0.5) -> T:
    attempt = 0
    while True:
        try:
            return func()
        except Exception as exc:  # pragma: no cover - repr handled
            attempt += 1
            if attempt > retries:
                raise
            reset_seconds = _get_rate_limit_reset(exc)
            delay = min(base_delay * (2 ** (attempt - 1)) + random.random() * base_delay, 30.0)
            if reset_seconds is not None:
                delay = max(delay, reset_seconds)
            time.sleep(delay)


def _get_rate_limit_reset(exc: Exception) -> float | None:
    response = getattr(exc, "response", None)
    if response and hasattr(response, "headers"):
        headers = getattr(response, "headers")
        reset = headers.get("X-Contentful-RateLimit-Reset") if headers else None
        if reset:
            try:
                return float(reset)
            except ValueError:
                return None
    return None
