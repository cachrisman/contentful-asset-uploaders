"""Configuration helpers for the Contentful uploader."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Iterable, List, Optional


@dataclass
class AppConfig:
    space_id: str
    environment_id: str
    token: str
    directory: Optional[str]
    files: List[str]
    concurrency: int
    dry_run: bool
    verbose: bool
    json: bool
    retries: int


def build_config(**kwargs: object) -> AppConfig:
    files: List[str] = []
    raw_files = kwargs.get("files")
    if isinstance(raw_files, str):
        files = [chunk.strip() for chunk in raw_files.split(",") if chunk.strip()]
    elif isinstance(raw_files, Iterable):
        files = [str(item) for item in raw_files]

    concurrency = int(kwargs.get("concurrency", 5))
    retries = int(kwargs.get("retries", 3))

    return AppConfig(
        space_id=str(kwargs["space"]),
        environment_id=str(kwargs["env"]),
        token=str(kwargs["token"]),
        directory=kwargs.get("dir") and str(kwargs.get("dir")),
        files=files,
        concurrency=concurrency,
        dry_run=bool(kwargs.get("dry_run", False)),
        verbose=bool(kwargs.get("verbose", False)),
        json=bool(kwargs.get("json", False)),
        retries=retries,
    )


def validate_config(config: AppConfig) -> None:
    if not config.directory and not config.files:
        raise ValueError("Provide either --dir or --files")
