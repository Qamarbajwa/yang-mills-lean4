"""
Governance unit tests for Rule 7 (7A-7F) Tarjan-SCC 4-tier transitive harvester
and Depth-2 module rollup in reality_bridge_harvester.py.
"""

from __future__ import annotations

import sys
from pathlib import Path

OBSIDIAN_SCRIPTS = Path(r"D:\Comfy UI\idea memory\obsidian brains\big picture\scripts")
if str(OBSIDIAN_SCRIPTS) not in sys.path:
    sys.path.insert(0, str(OBSIDIAN_SCRIPTS))

from reality_bridge_harvester import (  # noqa: E402
    TIER_V1_ZERO_SORRY,
    TIER_V2_PARTIAL_OR_PUBLISHED,
    TIER_V4_WITHDRAWN,
    classify_local_file_tier,
    propagate_transitive_tiers,
    rollup_depth2_blocks,
)


def test_clean_v1_importing_deep_sorry_degrades_to_v2_with_witness_path() -> None:
    files = {
        "ext/pkgA/mod1/Top.lean": "theorem t : True := trivial",
        "ext/pkgA/mod1/Mid.lean": "theorem m : True := trivial",
        "ext/pkgA/mod1/Leaf.lean": "theorem l : False := by sorryAx",
    }
    local_tiers = {}
    reasons = {}
    for k, content in files.items():
        t, r = classify_local_file_tier(k, content)
        local_tiers[k] = t
        reasons[k] = r

    edges = {
        "ext/pkgA/mod1/Top.lean": ["ext/pkgA/mod1/Mid.lean"],
        "ext/pkgA/mod1/Mid.lean": ["ext/pkgA/mod1/Leaf.lean"],
        "ext/pkgA/mod1/Leaf.lean": [],
    }
    res = propagate_transitive_tiers(local_tiers, edges, reasons)
    assert res["ext/pkgA/mod1/Top.lean"]["local_tier"] == TIER_V1_ZERO_SORRY
    assert res["ext/pkgA/mod1/Top.lean"]["effective_tier"] == TIER_V2_PARTIAL_OR_PUBLISHED
    assert res["ext/pkgA/mod1/Top.lean"]["taint_witness_path"] == [
        "ext/pkgA/mod1/Top.lean",
        "ext/pkgA/mod1/Mid.lean",
        "ext/pkgA/mod1/Leaf.lean",
    ]


def test_withdrawn_node_taints_transitive_callers_to_v4() -> None:
    files = {
        "ext/pkgB/mod1/Main.lean": "theorem ok : True := trivial",
        "ext/pkgB/mod1/Bad.lean": "-- withdrawn due to fatal erratum\naxiom False : Prop",
    }
    local_tiers, reasons = {}, {}
    for k, content in files.items():
        local_tiers[k], reasons[k] = classify_local_file_tier(k, content)

    res = propagate_transitive_tiers(
        local_tiers,
        {"ext/pkgB/mod1/Main.lean": ["ext/pkgB/mod1/Bad.lean"], "ext/pkgB/mod1/Bad.lean": []},
        reasons,
    )
    assert res["ext/pkgB/mod1/Bad.lean"]["effective_tier"] == TIER_V4_WITHDRAWN
    assert res["ext/pkgB/mod1/Main.lean"]["effective_tier"] == TIER_V4_WITHDRAWN
    assert res["ext/pkgB/mod1/Main.lean"]["taint_witness_path"][-1] == "ext/pkgB/mod1/Bad.lean"


def test_cyclic_import_scc_resolves_deterministically() -> None:
    files = {
        "ext/pkgC/mod1/A.lean": "theorem a : True := trivial",
        "ext/pkgC/mod1/B.lean": "theorem b : True := by sorry",
    }
    local_tiers, reasons = {}, {}
    for k, content in files.items():
        local_tiers[k], reasons[k] = classify_local_file_tier(k, content)

    edges = {
        "ext/pkgC/mod1/A.lean": ["ext/pkgC/mod1/B.lean"],
        "ext/pkgC/mod1/B.lean": ["ext/pkgC/mod1/A.lean"],
    }
    res1 = propagate_transitive_tiers(local_tiers, edges, reasons)
    res2 = propagate_transitive_tiers(local_tiers, edges, reasons)
    assert res1 == res2
    assert res1["ext/pkgC/mod1/A.lean"]["scc_size"] == 2
    assert res1["ext/pkgC/mod1/A.lean"]["effective_tier"] == TIER_V2_PARTIAL_OR_PUBLISHED
    assert res1["ext/pkgC/mod1/B.lean"]["effective_tier"] == TIER_V2_PARTIAL_OR_PUBLISHED


def test_mixed_depth2_folder_preserves_independent_v1_and_logs_worst_package_tier() -> None:
    files = {
        "ext/pkgD/mod1/CleanSolo.lean": "theorem solo : True := trivial",
        "ext/pkgD/mod1/HasSorry.lean": "theorem bad : True := by sorry",
    }
    local_tiers, reasons = {}, {}
    for k, content in files.items():
        local_tiers[k], reasons[k] = classify_local_file_tier(k, content)

    res = propagate_transitive_tiers(
        local_tiers,
        {"ext/pkgD/mod1/CleanSolo.lean": [], "ext/pkgD/mod1/HasSorry.lean": []},
        reasons,
    )
    assert res["ext/pkgD/mod1/CleanSolo.lean"]["effective_tier"] == TIER_V1_ZERO_SORRY
    blocks = rollup_depth2_blocks(res)
    blk = blocks["ext/pkgD/mod1"]
    assert blk["file_count"] == 2
    assert blk["v1_clean_file_count"] == 1
    assert blk["worst_package_tier"] == TIER_V2_PARTIAL_OR_PUBLISHED


def test_pruned_dirs_binaries_and_bounded_chunk_v4_detection(tmp_path: Path) -> None:
    from reality_bridge_harvester import NONFORMAL_MAX_BYTES, run_live_harvest_rule7

    root = tmp_path / "ext_root"
    (root / "pkg" / "sub").mkdir(parents=True)
    (root / ".git").mkdir()
    (root / ".lake" / "build").mkdir(parents=True)

    # Pruned build/VCS dirs and binary artifacts must never be parsed
    (root / ".git" / "bad.lean").write_text("axiom False : Prop", encoding="utf-8")
    (root / ".lake" / "build" / "cached.lean").write_text("theorem x := by sorry", encoding="utf-8")
    (root / "pkg" / "sub" / "weights.pt").write_bytes(b"withdrawn binary")
    (root / "pkg" / "sub" / "archive.tar.gz").write_bytes(b"retracted tarball")
    (root / "pkg" / "sub" / "mod.olean").write_bytes(b"sorryAx")

    # Clean formal Lean file -> V1
    (root / "pkg" / "sub" / "Clean.lean").write_text("theorem ok : True := trivial\n", encoding="utf-8")

    # Non-formal header retraction within 256 KB -> V4
    (root / "pkg" / "sub" / "retracted_note.md").write_text("Notice: this preprint was withdrawn.\n", encoding="utf-8")

    # Non-formal marker PAST 256 KB cap must be ignored by bounded header scan
    big_pad = "a" * (NONFORMAL_MAX_BYTES + 1024) + "\nwithdrawn\n"
    (root / "pkg" / "sub" / "huge_appendix.txt").write_text(big_pad, encoding="utf-8")

    out_json = tmp_path / "harvest_out.json"
    rep = run_live_harvest_rule7(
        roots=[("ext_root", root), ("missing_root", tmp_path / "does_not_exist")],
        out_report=out_json,
    )
    assert out_json.exists()
    assert rep["roots"]["ext_root"] == "scanned"
    assert rep["roots"]["missing_root"] == "absent_on_disk"
    assert rep["scan_stats"]["dirs_pruned"] >= 2
    assert rep["scan_stats"]["binaries_pruned"] >= 3
    assert rep["scan_stats"]["formal_files_parsed"] == 1
    assert rep["tier_file_counts"]["V1"] == 1
    assert rep["tier_file_counts"]["V4"] == 1
    assert len(rep["sha256"]) == 64
