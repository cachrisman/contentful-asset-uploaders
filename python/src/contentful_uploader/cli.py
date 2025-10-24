"""Command-line interface using Click."""

from __future__ import annotations

import click

from .config import AppConfig, build_config, validate_config
from .uploader import run_uploader


@click.command()
@click.option("--space", envvar="CONTENTFUL_SPACE_ID", required=True, help="Contentful space ID")
@click.option("--env", envvar="CONTENTFUL_ENV_ID", required=True, help="Contentful environment ID")
@click.option("--token", envvar="CONTENTFUL_CMA_TOKEN", required=True, help="Contentful CMA token")
@click.option("--dir", type=click.Path(file_okay=False), help="Directory containing files to upload")
@click.option("--files", help="Comma-separated list of files to upload")
@click.option("--concurrency", default=5, show_default=True, help="Maximum concurrent uploads")
@click.option("--dry-run", is_flag=True, help="Simulate uploads without hitting Contentful")
@click.option("--verbose", is_flag=True, help="Enable verbose logging")
@click.option("--json", "json_output", is_flag=True, help="Emit JSON output")
@click.option("--retries", default=3, show_default=True, help="Retry attempts for transient failures")
def main(**kwargs: object) -> None:
    """Entry point for the CLI."""
    kwargs["json"] = kwargs.pop("json_output")
    config = build_config(**kwargs)
    validate_config(config)
    summary = run_uploader(config)
    if config.json:
        return
    if summary["failed"]:
        raise SystemExit(1)


if __name__ == "__main__":  # pragma: no cover
    main()
