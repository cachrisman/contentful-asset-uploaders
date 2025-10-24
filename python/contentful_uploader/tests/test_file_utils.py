"""Tests for file utility functions."""

import pytest
from pathlib import Path
from unittest.mock import patch, MagicMock

from contentful_uploader.utils.file_utils import (
    discover_files,
    validate_file,
    get_file_extension,
    is_image_file,
    is_video_file,
    is_audio_file
)


class TestFileUtils:
    """Test cases for file utility functions."""
    
    def test_discover_files(self, tmp_path):
        """Test file discovery in directory."""
        # Create test files
        (tmp_path / 'file1.jpg').write_bytes(b'fake image data')
        (tmp_path / 'file2.png').write_bytes(b'fake image data')
        (tmp_path / 'subdir').mkdir()
        (tmp_path / 'subdir' / 'file3.txt').write_bytes(b'fake text data')
        
        files = discover_files(str(tmp_path))
        
        assert len(files) == 3
        file_names = [f.name for f in files]
        assert 'file1.jpg' in file_names
        assert 'file2.png' in file_names
        assert 'file3.txt' in file_names
    
    def test_discover_files_with_patterns(self, tmp_path):
        """Test file discovery with pattern filtering."""
        # Create test files
        (tmp_path / 'file1.jpg').write_bytes(b'fake image data')
        (tmp_path / 'file2.png').write_bytes(b'fake image data')
        (tmp_path / 'file3.txt').write_bytes(b'fake text data')
        
        files = discover_files(str(tmp_path), ['*.jpg', '*.png'])
        
        assert len(files) == 2
        file_names = [f.name for f in files]
        assert 'file1.jpg' in file_names
        assert 'file2.png' in file_names
        assert 'file3.txt' not in file_names
    
    def test_validate_file(self, tmp_path):
        """Test file validation."""
        test_file = tmp_path / 'test.txt'
        test_file.write_bytes(b'test content')
        
        assert validate_file(str(test_file)) is True
        assert validate_file(str(tmp_path / 'nonexistent.txt')) is False
    
    def test_get_file_extension(self):
        """Test file extension extraction."""
        assert get_file_extension('test.jpg') == '.jpg'
        assert get_file_extension('test.PNG') == '.png'
        assert get_file_extension('test') == ''
        assert get_file_extension('test.tar.gz') == '.gz'
    
    def test_is_image_file(self):
        """Test image file detection."""
        assert is_image_file('test.jpg') is True
        assert is_image_file('test.jpeg') is True
        assert is_image_file('test.png') is True
        assert is_image_file('test.gif') is True
        assert is_image_file('test.webp') is True
        assert is_image_file('test.svg') is True
        assert is_image_file('test.txt') is False
        assert is_image_file('test.mp4') is False
    
    def test_is_video_file(self):
        """Test video file detection."""
        assert is_video_file('test.mp4') is True
        assert is_video_file('test.avi') is True
        assert is_video_file('test.mov') is True
        assert is_video_file('test.wmv') is True
        assert is_video_file('test.flv') is True
        assert is_video_file('test.webm') is True
        assert is_video_file('test.mkv') is True
        assert is_video_file('test.txt') is False
        assert is_video_file('test.jpg') is False
    
    def test_is_audio_file(self):
        """Test audio file detection."""
        assert is_audio_file('test.mp3') is True
        assert is_audio_file('test.wav') is True
        assert is_audio_file('test.flac') is True
        assert is_audio_file('test.aac') is True
        assert is_audio_file('test.ogg') is True
        assert is_audio_file('test.m4a') is True
        assert is_audio_file('test.txt') is False
        assert is_audio_file('test.jpg') is False