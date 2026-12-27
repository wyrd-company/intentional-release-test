"""Smoke tests for wyrd_intentional_release_test."""

from __future__ import annotations

import unittest

from wyrd_intentional_release_test import greet, package_version


class TestPackage(unittest.TestCase):
    def test_greet_default(self) -> None:
        self.assertEqual(greet(), "hello, world")

    def test_greet_named(self) -> None:
        self.assertEqual(greet("testpypi"), "hello, testpypi")

    def test_package_version_non_empty(self) -> None:
        self.assertTrue(package_version())


if __name__ == "__main__":
    unittest.main()
