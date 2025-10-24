"""File information data class."""

from dataclasses import dataclass


@dataclass
class FileInfo:
    """Information about a file to be uploaded."""
    path: str
    name: str
    size: int
    mime_type: str
    relative_path: str