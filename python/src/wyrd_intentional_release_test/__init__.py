"""Minimal testbed package for the Intentional Release Wave 3 PyPI pilot."""

from __future__ import annotations

from importlib.metadata import PackageNotFoundError, version as _dist_version

__all__ = ["greet", "package_version"]


def greet(name: str = "world") -> str:
    """Return a greeting from the Wave 3 TestPyPI pilot package."""
    return f"hello, {name}"


def package_version() -> str:
    """Return the installed distribution version."""
    try:
        return _dist_version("wyrd-intentional-release-test")
    except PackageNotFoundError:
        return "0.0.0"
