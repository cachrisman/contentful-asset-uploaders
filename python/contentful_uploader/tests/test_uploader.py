"""Tests for the uploader module."""

import asyncio
import pytest
from unittest.mock import Mock, patch, AsyncMock
from pathlib import Path

from contentful_uploader.uploader import ContentfulUploader
from contentful_uploader.types import UploadOptions, FileInfo


class TestContentfulUploader:
    """Test cases for ContentfulUploader."""
    
    @pytest.fixture
    def options(self):
        """Create test upload options."""
        return UploadOptions(
            space_id='test-space',
            environment_id='master',
            access_token='test-token',
            directory='/test/dir',
            concurrency=2,
            dry_run=False,
            verbose=False,
            json_output=False,
            publish=True
        )
    
    @pytest.fixture
    def uploader(self, options):
        """Create test uploader instance."""
        return ContentfulUploader(options)
    
    @pytest.fixture
    def mock_files(self):
        """Create mock file list."""
        return [
            FileInfo(
                path='/test/dir/file1.jpg',
                name='file1.jpg',
                size=1024,
                mime_type='image/jpeg',
                relative_path='file1.jpg'
            ),
            FileInfo(
                path='/test/dir/file2.png',
                name='file2.png',
                size=2048,
                mime_type='image/png',
                relative_path='file2.png'
            )
        ]
    
    @pytest.mark.asyncio
    async def test_upload_success(self, uploader, mock_files):
        """Test successful upload."""
        with patch.object(uploader, '_discover_files', return_value=mock_files), \
             patch.object(uploader, '_upload_file', return_value=Mock(success=True)):
            
            stats = await uploader.upload()
            
            assert stats.total == 2
            assert stats.successful == 2
            assert stats.failed == 0
            assert stats.duration > 0
    
    @pytest.mark.asyncio
    async def test_upload_dry_run(self, options, mock_files):
        """Test dry run mode."""
        options.dry_run = True
        uploader = ContentfulUploader(options)
        
        with patch.object(uploader, '_discover_files', return_value=mock_files):
            stats = await uploader.upload()
            
            assert stats.total == 2
            assert stats.successful == 0
            assert stats.failed == 0
            assert stats.skipped == 2
    
    @pytest.mark.asyncio
    async def test_upload_empty_directory(self, uploader):
        """Test upload with empty directory."""
        with patch.object(uploader, '_discover_files', return_value=[]):
            stats = await uploader.upload()
            
            assert stats.total == 0
            assert stats.successful == 0
            assert stats.failed == 0
            assert stats.skipped == 0
    
    @pytest.mark.asyncio
    async def test_discover_files_from_directory(self, uploader):
        """Test file discovery from directory."""
        with patch('contentful_uploader.utils.file_utils.discover_files') as mock_discover:
            mock_discover.return_value = mock_files
            
            files = await uploader._discover_files()
            
            assert len(files) == 2
            mock_discover.assert_called_once_with('/test/dir')
    
    @pytest.mark.asyncio
    async def test_discover_files_from_list(self, options):
        """Test file discovery from file list."""
        options.directory = None
        options.files = ['/test/file1.jpg', '/test/file2.png']
        uploader = ContentfulUploader(options)
        
        with patch('contentful_uploader.utils.file_utils.validate_file', return_value=True), \
             patch('pathlib.Path.stat') as mock_stat:
            
            mock_stat.return_value.st_size = 1024
            
            files = await uploader._discover_files()
            
            assert len(files) == 2
            assert files[0].name == 'file1.jpg'
            assert files[1].name == 'file2.png'
    
    def test_calculate_stats(self, uploader):
        """Test statistics calculation."""
        from contentful_uploader.types import UploadResult, UploadStatus
        
        results = [
            UploadResult(success=True, file='file1.jpg', size=1024, status=UploadStatus.SUCCESS),
            UploadResult(success=True, file='file2.jpg', size=2048, status=UploadStatus.SUCCESS),
            UploadResult(success=False, file='file3.jpg', size=512, status=UploadStatus.FAILED),
        ]
        
        stats = uploader._calculate_stats(results, 1.5)
        
        assert stats.total == 3
        assert stats.successful == 2
        assert stats.failed == 1
        assert stats.skipped == 0
        assert stats.duration == 1.5