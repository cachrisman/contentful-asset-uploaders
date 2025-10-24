"""File utility functions."""

import os
import mimetypes
from pathlib import Path
from typing import List, Optional
from .file_info import FileInfo


def discover_files(directory: str, patterns: Optional[List[str]] = None) -> List[FileInfo]:
    """Discover files in a directory, optionally filtered by patterns."""
    files: List[FileInfo] = []
    directory_path = Path(directory)
    
    if not directory_path.exists() or not directory_path.is_dir():
        return files
    
    for file_path in directory_path.rglob("*"):
        if file_path.is_file():
            relative_path = file_path.relative_to(directory_path)
            
            # Apply pattern filtering if provided
            if patterns:
                if not any(pattern in str(relative_path) or pattern in file_path.name 
                          for pattern in patterns):
                    continue
            
            mime_type, _ = mimetypes.guess_type(str(file_path))
            if not mime_type:
                mime_type = "application/octet-stream"
            
            files.append(FileInfo(
                path=str(file_path),
                name=file_path.name,
                size=file_path.stat().st_size,
                mime_type=mime_type,
                relative_path=str(relative_path)
            ))
    
    return files


def validate_file(file_path: str) -> bool:
    """Validate that a file exists and is readable."""
    try:
        path = Path(file_path)
        return path.exists() and path.is_file() and path.stat().st_size > 0
    except (OSError, IOError):
        return False


def get_file_extension(file_path: str) -> str:
    """Get the file extension in lowercase."""
    return Path(file_path).suffix.lower()


def is_image_file(file_path: str) -> bool:
    """Check if a file is an image based on its extension."""
    image_extensions = {'.jpg', '.jpeg', '.png', '.gif', '.webp', '.svg', '.bmp', '.tiff'}
    return get_file_extension(file_path) in image_extensions


def is_video_file(file_path: str) -> bool:
    """Check if a file is a video based on its extension."""
    video_extensions = {'.mp4', '.avi', '.mov', '.wmv', '.flv', '.webm', '.mkv'}
    return get_file_extension(file_path) in video_extensions


def is_audio_file(file_path: str) -> bool:
    """Check if a file is an audio file based on its extension."""
    audio_extensions = {'.mp3', '.wav', '.flac', '.aac', '.ogg', '.m4a'}
    return get_file_extension(file_path) in audio_extensions