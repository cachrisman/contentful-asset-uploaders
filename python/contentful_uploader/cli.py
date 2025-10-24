"""Command-line interface for the Contentful uploader."""

import os
import sys
from typing import Optional, List

import click
from .uploader import ContentfulUploader
from .types import UploadOptions


@click.command()
@click.option(
    '--space', '-s',
    required=True,
    help='Contentful Space ID'
)
@click.option(
    '--env', '-e',
    default='master',
    help='Contentful Environment ID'
)
@click.option(
    '--token', '-t',
    required=True,
    help='Contentful Management API Token'
)
@click.option(
    '--dir', '-d',
    help='Directory to upload files from'
)
@click.option(
    '--files', '-f',
    multiple=True,
    help='Specific files to upload (can be used multiple times)'
)
@click.option(
    '--concurrency', '-c',
    default=5,
    help='Number of concurrent uploads'
)
@click.option(
    '--dry-run',
    is_flag=True,
    help='Show what would be uploaded without actually uploading'
)
@click.option(
    '--verbose', '-v',
    is_flag=True,
    help='Enable verbose output'
)
@click.option(
    '--json',
    is_flag=True,
    help='Output results in JSON format'
)
@click.option(
    '--publish/--no-publish',
    default=True,
    help='Publish assets after upload'
)
@click.version_option(version='1.0.0')
def main(
    space: str,
    env: str,
    token: str,
    dir: Optional[str],
    files: List[str],
    concurrency: int,
    dry_run: bool,
    verbose: bool,
    json: bool,
    publish: bool
) -> None:
    """Upload assets to Contentful."""
    
    # Check for environment variables if not provided via CLI
    space_id = space or os.getenv('CONTENTFUL_SPACE_ID')
    environment_id = env or os.getenv('CONTENTFUL_ENV_ID', 'master')
    access_token = token or os.getenv('CONTENTFUL_CMA_TOKEN')
    
    if not space_id or not access_token:
        click.echo("Error: Missing required parameters", err=True)
        click.echo("Please provide --space and --token, or set CONTENTFUL_SPACE_ID and CONTENTFUL_CMA_TOKEN environment variables", err=True)
        sys.exit(1)
    
    if not dir and not files:
        click.echo("Error: Either --dir or --files must be specified", err=True)
        sys.exit(1)
    
    options = UploadOptions(
        space_id=space_id,
        environment_id=environment_id,
        access_token=access_token,
        directory=dir,
        files=list(files) if files else None,
        concurrency=concurrency,
        dry_run=dry_run,
        verbose=verbose,
        json_output=json,
        publish=publish
    )
    
    try:
        uploader = ContentfulUploader(options)
        stats = asyncio.run(uploader.upload())
        
        if stats.failed > 0:
            sys.exit(1)
    except Exception as error:
        click.echo(f"Upload failed: {error}", err=True)
        sys.exit(1)


if __name__ == '__main__':
    import asyncio
    main()