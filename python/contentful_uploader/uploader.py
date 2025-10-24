"""Contentful uploader implementation."""

import asyncio
import json
import time
from pathlib import Path
from typing import List, Optional

import contentful_management
from asyncio_throttle import Throttler

from .types import UploadOptions, UploadResult, UploadStats, FileInfo, UploadStatus
from .utils.retry_utils import RetryManager
from .utils.file_utils import discover_files, validate_file


class ContentfulUploader:
    """Main uploader class for Contentful assets."""
    
    def __init__(self, options: UploadOptions):
        """Initialize the uploader with options."""
        self.options = options
        self.retry_manager = RetryManager()
        self.throttler = Throttler(rate_limit=options.concurrency)
    
    async def upload(self) -> UploadStats:
        """Upload files to Contentful."""
        start_time = time.time()
        files = await self._discover_files()
        
        if not files:
            print("No files found to upload.")
            return UploadStats(
                total=0,
                successful=0,
                failed=0,
                skipped=0,
                duration=0.0
            )
        
        print(f"Found {len(files)} files to upload.")
        
        if self.options.dry_run:
            print("Dry run mode - files that would be uploaded:")
            for file in files:
                print(f"  - {file.relative_path} ({file.size} bytes, {file.mime_type})")
            return UploadStats(
                total=len(files),
                successful=0,
                failed=0,
                skipped=len(files),
                duration=time.time() - start_time
            )
        
        # Create semaphore for concurrency control
        semaphore = asyncio.Semaphore(self.options.concurrency)
        
        # Upload files concurrently
        tasks = [
            self._upload_file_with_semaphore(semaphore, file) 
            for file in files
        ]
        
        results = await asyncio.gather(*tasks, return_exceptions=True)
        
        # Process results
        upload_results: List[UploadResult] = []
        for i, result in enumerate(results):
            if isinstance(result, Exception):
                upload_results.append(UploadResult(
                    success=False,
                    error=str(result),
                    file=files[i].path,
                    size=files[i].size,
                    status=UploadStatus.FAILED
                ))
            else:
                upload_results.append(result)
        
        stats = self._calculate_stats(upload_results, time.time() - start_time)
        self._print_results(upload_results, stats)
        
        return stats
    
    async def _discover_files(self) -> List[FileInfo]:
        """Discover files to upload."""
        if self.options.files:
            files: List[FileInfo] = []
            
            for file_path in self.options.files:
                if validate_file(file_path):
                    path = Path(file_path)
                    mime_type, _ = __import__('mimetypes').guess_type(file_path)
                    if not mime_type:
                        mime_type = "application/octet-stream"
                    
                    files.append(FileInfo(
                        path=file_path,
                        name=path.name,
                        size=path.stat().st_size,
                        mime_type=mime_type,
                        relative_path=path.name
                    ))
                else:
                    print(f"Warning: File not found or invalid: {file_path}")
            
            return files
        
        if self.options.directory:
            return discover_files(self.options.directory)
        
        raise ValueError("Either directory or files must be specified")
    
    async def _upload_file_with_semaphore(
        self, 
        semaphore: asyncio.Semaphore, 
        file: FileInfo
    ) -> UploadResult:
        """Upload a file with semaphore for concurrency control."""
        async with semaphore:
            async with self.throttler:
                return await self._upload_file(file)
    
    async def _upload_file(self, file: FileInfo) -> UploadResult:
        """Upload a single file to Contentful."""
        try:
            return await self.retry_manager.execute(
                lambda: self._perform_upload(file),
                f"Upload {file.relative_path}"
            )
        except Exception as error:
            error_message = str(error)
            
            if self.options.verbose:
                print(f"✗ Failed: {file.relative_path} - {error_message}")
            
            return UploadResult(
                success=False,
                error=error_message,
                file=file.path,
                size=file.size,
                status=UploadStatus.FAILED
            )
    
    async def _perform_upload(self, file: FileInfo) -> UploadResult:
        """Perform the actual upload operation."""
        client = contentful_management.Client(self.options.access_token)
        space = client.spaces().find(self.options.space_id)
        environment = space.environments().find(self.options.environment_id)
        
        # Read file content
        with open(file.path, 'rb') as f:
            file_content = f.read()
        
        # Create upload
        upload = environment.uploads().create(file_content)
        
        # Create asset
        asset = environment.assets().create(
            None,
            {
                'fields': {
                    'title': {
                        self.options.environment_id: file.name
                    },
                    'file': {
                        self.options.environment_id: {
                            'fileName': file.name,
                            'contentType': file.mime_type,
                            'uploadFrom': {
                                'sys': {
                                    'type': 'Link',
                                    'linkType': 'Upload',
                                    'id': upload.id
                                }
                            }
                        }
                    }
                }
            }
        )
        
        # Process and publish asset
        processed_asset = asset.process_for_all_locales()
        if self.options.publish:
            published_asset = processed_asset.publish()
        else:
            published_asset = processed_asset
        
        if self.options.verbose:
            print(f"✓ Uploaded: {file.relative_path} -> {published_asset.id}")
        
        return UploadResult(
            success=True,
            asset_id=published_asset.id,
            url=published_asset.fields['file'][self.options.environment_id]['url'],
            file=file.path,
            size=file.size,
            status=UploadStatus.SUCCESS
        )
    
    def _calculate_stats(
        self, 
        results: List[UploadResult], 
        duration: float
    ) -> UploadStats:
        """Calculate upload statistics."""
        successful = sum(1 for r in results if r.success)
        failed = sum(1 for r in results if not r.success)
        skipped = sum(1 for r in results if r.status == UploadStatus.SKIPPED)
        
        return UploadStats(
            total=len(results),
            successful=successful,
            failed=failed,
            skipped=skipped,
            duration=duration
        )
    
    def _print_results(self, results: List[UploadResult], stats: UploadStats) -> None:
        """Print upload results."""
        if self.options.json_output:
            output = {
                'stats': {
                    'total': stats.total,
                    'successful': stats.successful,
                    'failed': stats.failed,
                    'skipped': stats.skipped,
                    'duration': stats.duration
                },
                'results': [
                    {
                        'success': r.success,
                        'asset_id': r.asset_id,
                        'url': r.url,
                        'file': r.file,
                        'size': r.size,
                        'error': r.error
                    }
                    for r in results
                ]
            }
            print(json.dumps(output, indent=2))
            return
        
        print("\n=== Upload Results ===")
        print(f"Total: {stats.total}")
        print(f"Successful: {stats.successful}")
        print(f"Failed: {stats.failed}")
        print(f"Skipped: {stats.skipped}")
        print(f"Duration: {stats.duration:.2f}s")
        
        if stats.failed > 0:
            print("\nFailed uploads:")
            for result in results:
                if not result.success:
                    print(f"  - {result.file}: {result.error}")