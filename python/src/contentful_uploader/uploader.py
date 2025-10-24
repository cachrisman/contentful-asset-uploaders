"""Upload workflow."""

from __future__ import annotations

import json
import mimetypes
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
from typing import Any, Dict, List

try:
    from contentful_management import Client  # type: ignore
except ImportError:  # pragma: no cover - handled during runtime
    Client = None  # type: ignore

from .config import AppConfig
from .file_discovery import discover_files
from .logger import Logger
from .retry import with_retry

mimetypes.init()


class UploadError(RuntimeError):
    """Custom error wrapper."""


UploadResult = Dict[str, Any]


def run_uploader(config: AppConfig) -> Dict[str, Any]:
    logger = Logger(config.verbose)
    files = discover_files(config.directory, config.files)
    if not files:
        raise UploadError("No files found to upload")

    if config.dry_run:
        logger.info("Dry run enabled, no requests will be sent")

    if not config.dry_run and Client is None:
        raise UploadError("contentful-management package is required for live uploads")

    client = Client(config.token) if not config.dry_run else None
    environment = None
    if client is not None:
        environment = client.environments(config.space_id).find(config.environment_id)

    results: List[UploadResult] = []
    with ThreadPoolExecutor(max_workers=config.concurrency) as executor:
        future_map = {
            executor.submit(_process_file, path, client, environment, config): path for path in files
        }
        for future in as_completed(future_map):
            path = future_map[future]
            try:
                result = future.result()
                results.append(result)
            except Exception as exc:  # pragma: no cover - handled below
                logger.error(f"Failed to upload {path}: {exc}")
                results.append({"file": str(path), "assetId": None, "published": False, "error": str(exc)})

    total = len(results)
    succeeded = len([r for r in results if not r.get("error")])
    failed = total - succeeded
    summary = {"results": results, "total": total, "succeeded": succeeded, "failed": failed}

    if config.json:
        print(json.dumps(summary, indent=2, default=str))
    else:
        logger.info(f"Processed {total} files")
        logger.info(f"Succeeded: {succeeded}, Failed: {failed}")

    return summary


def _process_file(path: Path, client: Client | None, environment: Any, config: AppConfig) -> UploadResult:
    if config.dry_run or client is None or environment is None:
        return {"file": str(path), "assetId": None, "published": False}

    def _upload() -> Dict[str, Any]:
        with path.open("rb") as handle:
            upload = client.uploads(config.space_id).create(handle)
        asset = environment.assets().create(
            None,
            {
                "fields": {
                    "title": {"en-US": path.name},
                    "file": {
                        "en-US": {
                            "fileName": path.name,
                            "contentType": _get_content_type(path),
                            "uploadFrom": {"sys": {"type": "Link", "linkType": "Upload", "id": upload.id}},
                        }
                    },
                }
            },
        )
        asset.process()
        asset.publish()
        return {"file": str(path), "assetId": asset.id, "published": True}

    return with_retry(_upload, retries=config.retries)


def _get_content_type(path: Path) -> str:
    guessed, _ = mimetypes.guess_type(path.name)
    return guessed or "application/octet-stream"
