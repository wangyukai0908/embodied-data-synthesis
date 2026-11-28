#!/usr/bin/env python3
"""Minimal unit checks for Bridge metrics contract helpers."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import write_bridge_metrics as wbm  # noqa: E402


class BridgeMetricsTests(unittest.TestCase):
    def test_example_metrics_validate(self) -> None:
        path = ROOT / "evidence" / "metrics" / "bridge_test_13.example.json"
        payload = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(wbm.validate(payload), [])

    def test_recorded_metrics_validate(self) -> None:
        path = ROOT / "evidence" / "metrics" / "bridge_test_13.json"
        payload = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(wbm.validate(payload), [])

    def test_reject_policy_gain_claim(self) -> None:
        payload = {
            "sample_id": "x",
            "input_frames": 1,
            "output_frames": 1,
            "resolution": "1x1",
            "fps_in": 1,
            "fps_out": 1,
            "action_dim": 7,
            "checkpoint_revision": "x",
            "tokenizer_revision": "x",
            "command": "x",
            "claim": "GR00T policy gain",
            "not_claims": ["dataset quality"],
        }
        errors = wbm.validate(payload)
        self.assertTrue(any("claim must be exactly" in e for e in errors))
        self.assertTrue(any("not_claims must include" in e for e in errors))

    def test_write_example_roundtrip(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "example.json"
            old_argv = sys.argv
            try:
                sys.argv = ["write_bridge_metrics.py", "--write-example", str(out)]
                self.assertEqual(wbm.main(), 0)
                sys.argv = ["write_bridge_metrics.py", "--check", str(out)]
                self.assertEqual(wbm.main(), 0)
            finally:
                sys.argv = old_argv


if __name__ == "__main__":
    raise SystemExit(unittest.main())
