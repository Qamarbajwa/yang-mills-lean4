from __future__ import annotations

import importlib.util
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import blueprint_sovereign_agent as bsa


def test_cap_0001_self_test_and_determinism():
    mod_path = ROOT / "scripts" / "agent_capabilities" / "oracle" / "cap-0001_weyl_2x2_riesz_equivariant_single_staple_ceiling.py"
    spec = importlib.util.spec_from_file_location("cap_0001", mod_path)
    assert spec is not None and spec.loader is not None
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)

    assert mod.self_test() is True
    r1 = mod.run_capability({"b": 2, "a": 1})
    r2 = mod.run_capability({"a": 1, "b": 2})
    assert r1 == r2
    assert r1["input_keys"] == ["a", "b"]


def test_boot_check_passes():
    agent = bsa.AegisBlueprintAgent(ROOT, bsa.DEFAULT_OBSIDIAN)
    res = agent.boot_check()
    assert res["manifest_ok"] is True
    assert res["constitution_parity"] is True
    assert res["active_capabilities_verified"] is True
    assert res["boot_ok"] is True


def test_constitution_hash_lock_rejects_mutation(tmp_path: Path):
    agent = bsa.AegisBlueprintAgent(tmp_path, tmp_path)
    reg = agent._read_registry()
    reg["immutable_constitution_sha256"] = "0" * 64
    try:
        agent._write_registry(reg)
        assert False, "Expected RuntimeError on constitution hash mutation"
    except RuntimeError as exc:
        assert "FATAL" in str(exc)


def test_foundry_promote_fails_closed_without_companion_test(tmp_path: Path):
    agent = bsa.AegisBlueprintAgent(tmp_path, tmp_path)
    rec = agent.register_capability_gap("oracle", "Dummy Cap", "No companion test")
    res = agent.foundry_promote(rec.cap_id)
    assert res["promoted"] is False
    assert "Missing companion pytest" in res["reason"]
