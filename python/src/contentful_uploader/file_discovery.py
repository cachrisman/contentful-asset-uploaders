"""File discovery utilities."""

from __future__ import annotations

from pathlib import Path
from typing import Iterable, List, Optional


def discover_files(directory: Optional[str], files: Iterable[str]) -> List[Path]:
    discovered: List[Path] = []

    for file_path in files:
        discovered.append(Path(file_path).resolve())

    if directory:
        base = Path(directory).resolve()
        for path in base.rglob("*"):
            if path.name.startswith("."):
                continue
            if any(part.startswith(".") and part != "." for part in path.relative_to(base).parts):
                continue
            if path.is_file():
                discovered.append(path)

    unique = sorted(set(discovered))
    return list(unique)
