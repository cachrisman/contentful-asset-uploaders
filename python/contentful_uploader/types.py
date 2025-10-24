"""Type definitions for the Contentful Uploader."""

from dataclasses import dataclass
from typing import List, Optional, Dict, Any
from enum import Enum


class UploadStatus(Enum):
    """Upload status enumeration."""
    SUCCESS = "success"
    FAILED = "failed"
    SKIPPED = "skipped"


@dataclass
class UploadOptions:
    """Configuration options for the uploader."""
    space_id: str
    environment_id: str
    access_token: str
    directory: Optional[str] = None
    files: Optional[List[str]] = None
    concurrency: int = 5
    dry_run: bool = False
    verbose: bool = False
    json_output: bool = False
    publish: bool = True


@dataclass
class UploadResult:
    """Result of a single file upload."""
    success: bool
    asset_id: Optional[str] = None
    url: Optional[str] = None
    error: Optional[str] = None
    file: str = ""
    size: int = 0
    status: UploadStatus = UploadStatus.FAILED


@dataclass
class UploadStats:
    """Overall upload statistics."""
    total: int = 0
    successful: int = 0
    failed: int = 0
    skipped: int = 0
    duration: float = 0.0


@dataclass
class RetryOptions:
    """Retry configuration options."""
    max_retries: int = 3
    base_delay: float = 1.0
    max_delay: float = 30.0
    backoff_factor: float = 2.0


@dataclass
class FileInfo:
    """Information about a file to be uploaded."""
    path: str
    name: str
    size: int
    mime_type: str
    relative_path: str