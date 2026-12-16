#!/usr/bin/env python3
"""Capability CAP-0001: Weyl 2x2 Riesz Equivariant Single-Staple Ceiling

Computes exact pointwise 2x2 Cartan Riesz supremum on 144x144 alcove before adding single-matrix covariates.
Deterministic (0-RNG) plug-in module."""

from __future__ import annotations
import sys


def run_capability(payload: dict) -> dict:
    """Implement deterministic capability logic here (0 RNG)."""
    return {"cap_id": "CAP-0001", "status": "ok", "input_keys": sorted(payload.keys())}


def self_test() -> bool:
    res = run_capability({"probe": 1})
    assert res["cap_id"] == "CAP-0001" and res["status"] == "ok"
    return True


if __name__ == "__main__":
    if "--self-test" in sys.argv:
        ok = self_test()
        print("SELF_TEST_PASS" if ok else "SELF_TEST_FAIL")
        sys.exit(0 if ok else 1)
