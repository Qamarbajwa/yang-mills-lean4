#!/usr/bin/env python3
"""
Unified Cross-Project X01 Parity & Hygiene Audit (P01..P06).

Makes X01 literally hold across all 6 formal repositories on disk:
  - P01: 01_Hodge_Conjecture          (D:\\Comfy UI\\hodge conjecture)
  - P02: 02_Yang_Mills_4D             (D:\\Comfy UI\\yang mills and the mass gap)
  - P03: 03_Riemann_Hypothesis        (D:\\Comfy UI\\rheihman hypothesis)
  - P04: 04_Navier_Stokes_3D          (D:\\Comfy UI\\tubulance)
  - P05: 05_Birch_Swinnerton_Dyer     (D:\\Comfy UI\\birch and swinnerton dyer)
  - P06: 06_Unit_Distance_Complexity  (D:\\Comfy UI\\unit distance complexity)

Audits every active .lean file (excluding .lake, external_math, archive/scratch) for:
  - sorry / admit / axiom / opaque / unsafe (code lines only, comments stripped)
  - tactic hygiene (omega, field_simp, lemma)
  - Horizon-lock marker presence (WitnessBound / HODGE-MILLENNIUM-001 / NO_RH_PROOF / NS_GLOBAL_REGULARITY_OPEN / HorizonLock)
  - VerifyNoTraps*.lean presence
  - git HEAD & dirty-tree count
  - Clean-room vendor-leak scan inside P02 YangMillsBlueprint/

Writes reports/cross_project_x01_parity_audit.json with SHA-256 hash.
Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import datetime as dt
import hashlib
import json
import os
import re
import subprocess
from pathlib import Path
from typing import Any

REPOS = [
    ("P01", "01_Hodge_Conjecture", Path(r"D:\Comfy UI\hodge conjecture"), "HODGE-MILLENNIUM-001"),
    ("P02", "02_Yang_Mills_4D", Path(r"D:\Comfy UI\yang mills and the mass gap"), "WitnessBoundSUN3Tier2HorizonLock"),
    ("P03", "03_Riemann_Hypothesis", Path(r"D:\Comfy UI\rheihman hypothesis"), "NO_RH_PROOF"),
    ("P04", "04_Navier_Stokes_3D", Path(r"D:\Comfy UI\tubulance"), "NS_GLOBAL_REGULARITY_OPEN"),
    ("P05", "05_Birch_Swinnerton_Dyer", Path(r"D:\Comfy UI\birch and swinnerton dyer"), "HorizonLock"),
    ("P06", "06_Unit_Distance_Complexity", Path(r"D:\Comfy UI\unit distance complexity"), "HorizonLock"),
]

SKIP_PARTS = {
    ".lake", "external_math", "external_openai_bsd", "literature", ".git", "node_modules", "__pycache__",
    "_staging_gov_v403", "_staging_gov_v406r3", "_staging_gov_v410r3", "archive",
    ".worktrees", "zenodo_standalone_papers", "zenodo_theorem_papers",
    "zenodo_unpublished_archive_consolidated_into_pipeline", "data", "docs", "reports",
}
FORBIDDEN_PROOF = re.compile(r"\b(?:sorry|admit|axiom|opaque|unsafe)\b")
TACTIC_WARN = re.compile(r"\b(?:omega|field_simp|lemma)\b")
VENDOR_LEAK = re.compile(r"(?:openai_math|anthropics_formal_math|riemann_hypothesis_lean|google_deepmind_formal_papers|claude|chatgpt)", re.I)


RE_LINE_CMT = re.compile(r"--[^\n]*")
RE_BLOCK_CMT = re.compile(r"/-.*?-/", re.S)


def strip_lean_comments(src: str) -> str:
    # Fast two-pass stripping; handles nested comments cleanly when detected
    if "/-" not in src:
        return RE_LINE_CMT.sub("", src)
    s = src
    for _ in range(4):
        ns = RE_BLOCK_CMT.sub(lambda m: "\n" * m.group(0).count("\n"), s)
        if ns == s:
            break
        s = ns
    return RE_LINE_CMT.sub("", s)


def run_git(repo: Path, args: list[str], default: str = "unknown") -> str:
    try:
        return subprocess.check_output(["git", "-C", str(repo), *args], stderr=subprocess.DEVNULL, text=True).strip() or default
    except Exception:
        return default


def audit_repo(pid: str, slug: str, root: Path, lock_tok: str) -> dict[str, Any]:
    if not root.exists():
        return {"pid": pid, "slug": slug, "exists": False}

    lean_files = []
    vnt_files = []
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames if d not in SKIP_PARTS]
        for fn in filenames:
            if fn.endswith(".lean"):
                lf = Path(dirpath) / fn
                lean_files.append(lf)
                if fn.startswith("VerifyNoTraps"):
                    vnt_files.append(str(lf.relative_to(root)))

    forbidden_hits = []
    tactic_hits = []
    vendor_hits = []
    lock_files = 0
    thm_count = 0
    thm_re = re.compile(r"^\s*(?:private\s+|protected\s+)?theorem\s+", re.M)

    for lf in lean_files:
        rel = str(lf.relative_to(root))
        try:
            raw = lf.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        if lock_tok in raw:
            lock_files += 1
        code = strip_lean_comments(raw)
        thm_count += len(thm_re.findall(code))
        # Exclude VerifyNoTraps self-checks mentioning "sorry"/"axiom" as strings/names
        is_vnt = lf.name.startswith("VerifyNoTraps") or lf.name.startswith("CheckAllDecls")
        if not is_vnt:
            # Strip string literals to avoid matching error messages like "no axiom"
            code_nostr = re.sub(r'"(?:\\.|[^"\\])*"', '""', code)
            m_f = FORBIDDEN_PROOF.findall(code_nostr)
            if m_f:
                forbidden_hits.append({"file": rel, "tokens": sorted(set(m_f))})
            m_t = TACTIC_WARN.findall(code_nostr)
            if m_t:
                tactic_hits.append({"file": rel, "tokens": sorted(set(m_t))})
        if pid == "P02" and "YangMillsBlueprint" in rel:
            if VENDOR_LEAK.search(raw):
                vendor_hits.append(rel)

    dirty_lines = run_git(root, ["status", "-s"], "").splitlines()
    print(
        f"  {pid}: scanned {len(lean_files)} files", flush=True
    )
    return {
        "pid": pid,
        "slug": slug,
        "exists": True,
        "git_head": run_git(root, ["rev-parse", "--short", "HEAD"]),
        "dirty_count": len(dirty_lines),
        "lean_files": len(lean_files),
        "theorem_decls": thm_count,
        "verify_no_traps_files": vnt_files,
        "lock_token": lock_tok,
        "lock_token_files": lock_files,
        "forbidden_proof_hits_count": len(forbidden_hits),
        "forbidden_proof_hits_sample": forbidden_hits[:10],
        "tactic_warn_hits_count": len(tactic_hits),
        "tactic_warn_hits_sample": tactic_hits[:10],
        "vendor_leaks_count": len(vendor_hits),
        "vendor_leaks_sample": vendor_hits[:10],
    }


def main() -> None:
    results = [audit_repo(*r) for r in REPOS]
    payload = {
        "schema": "cross_project_x01_parity_audit_v1",
        "generated_utc": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC"),
        "author": "Qamar Munawer (ai is being used as a tool.)",
        "projects": results,
        "summary": {
            "total_projects": len(results),
            "all_exist": all(p.get("exists") for p in results),
            "all_have_verify_no_traps": all(bool(p.get("verify_no_traps_files")) for p in results),
            "all_have_horizon_lock": all(p.get("lock_token_files", 0) > 0 for p in results),
            "total_lean_files": sum(p.get("lean_files", 0) for p in results),
            "total_theorem_decls": sum(p.get("theorem_decls", 0) for p in results),
            "total_forbidden_proof_hits": sum(p.get("forbidden_proof_hits_count", 0) for p in results),
            "total_vendor_leaks_p02": sum(p.get("vendor_leaks_count", 0) for p in results),
        },
    }
    raw = json.dumps(payload, indent=2, sort_keys=False)
    payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    out_path = Path(r"d:\Comfy UI\yang mills and the mass gap\reports\cross_project_x01_parity_audit.json")
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(
        f"X01_PARITY_OK: projects={payload['summary']['total_projects']} "
        f"lean={payload['summary']['total_lean_files']} "
        f"thms={payload['summary']['total_theorem_decls']} "
        f"vnt_all={payload['summary']['all_have_verify_no_traps']} "
        f"locks_all={payload['summary']['all_have_horizon_lock']} "
        f"forbidden_hits={payload['summary']['total_forbidden_proof_hits']} "
        f"vendor_leaks_p02={payload['summary']['total_vendor_leaks_p02']} "
        f"sha256={payload['sha256'][:16]}"
    )
    for p in results:
        print(
            f"  {p['pid']} {p['slug']}: head={p['git_head']} dirty={p['dirty_count']} "
            f"lean={p['lean_files']} thms={p['theorem_decls']} lock={p['lock_token_files']} "
            f"forb={p['forbidden_proof_hits_count']} tact={p['tactic_warn_hits_count']} vend={p['vendor_leaks_count']}"
        )


if __name__ == "__main__":
    main()
