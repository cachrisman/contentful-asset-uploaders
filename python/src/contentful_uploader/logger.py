"""Simple logger abstraction."""

from __future__ import annotations

from dataclasses import dataclass


@dataclass
class Logger:
    verbose: bool = False

    def info(self, message: str) -> None:
        print(message)

    def debug(self, message: str) -> None:
        if self.verbose:
            print(message)

    def error(self, message: str) -> None:
        print(message)
