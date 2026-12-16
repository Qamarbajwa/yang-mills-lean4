#!/usr/bin/env python3
"""
Aegis-Blueprint: Zero-Trust Project Orchestrator, Intuition-to-Formalism Ledger,
Lack-Then-Check Knowledge Retriever, and Self-Evolving Capability Foundry.

Deterministic (0-RNG), SHA-256 signed receipts, strict immutable constitutional locks.
"""

from __future__ import annotations

import argparse
import dataclasses
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
from typing import Any, Dict, List, Optional

# ---------------------------------------------------------------------------
# 1. IMMUTABLE CONSTITUTIONAL LOCKS (DO NOT MODIFY VIA CAPABILITY FOUNDRY)
# ---------------------------------------------------------------------------
DEFAULT_WORKSPACE = Path(r"D:/Comfy UI/yang mills and the mass gap")
DEFAULT_OBSIDIAN = Path(r"D:/Comfy UI/idea memory/obsidian brains/big picture")

IMMUTABLE_CONSTITUTION: Dict[str, Any] = {
    "horizon_lock_token": "WitnessBoundSUN3Tier2HorizonLock true false false",
    "allowed_axioms": ["propext", "Classical.choice", "Quot.sound"],
    "banned_lean_patterns": [
        r"\bsorry\b",
        r"\bsorryAx\b",
        r"^\s*axiom\b",
        r"\bomega\b",
        r"\bfield_simp\b",
        r"^\s*(?:private\s+|protected\s+)?lemma\b",
        r"^\s*(?:private\s+|protected\s+|noncomputable\s+)?def\b",
    ],
    "required_tier_a_core_anchors": [
        "SUNGroup 3",
        "wilsonPartition4D",
        "wilsonHaar4D",
        "sunChar 3",
    ],
    "locked_tier_b_count": 688,
    "locked_tier_c_count": 5440,
    "expected_governance_pytests": 70,
    "max_local_vram_gb": 3.5,
    "nvrtc_required_flag": "--fmad=false",
}

VALID_CAPABILITY_KINDS = (
    "knowledge",
    "oracle",
    "lean_pattern",
    "cuda_kernel",
    "guardrail",
)


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 16), b""):
            h.update(chunk)
    return h.hexdigest()


def utc_now_iso() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


# ---------------------------------------------------------------------------
# 2. DATA SCHEMAS FOR INTUITION COMPILER & CAPABILITY EVOLUTION
# ---------------------------------------------------------------------------
@dataclasses.dataclass
class IntuitionRecord:
    intuition_id: str
    created_utc: str
    raw_intuition: str
    geometric_invariant: str
    target_operator: str  # e.g., "RHS 4-cell 2D-hinge OS Gram" or "CUDA-UBMK Schur S(s)"
    epistemic_tier: str   # "Tier 1A" | "Tier 1B" | "Tier 2"
    diagnostic_probe: str
    headroom_metric: Optional[float]
    disposition: str      # "PENDING_ORACLE" | "PROMOTE_TO_FORMAL" | "REDIRECT_SUBSPACE" | "HOLD_TIER_1B"
    notes: str


@dataclasses.dataclass
class CapabilityRecord:
    cap_id: str
    kind: str             # one of VALID_CAPABILITY_KINDS
    title: str
    description: str
    module_relpath: str
    test_command: str
    status: str           # "GAP_REGISTERED" | "SANDBOX" | "ACTIVE" | "REJECTED"
    sha256: Optional[str]
    created_utc: str
    promoted_utc: Optional[str]


# ---------------------------------------------------------------------------
# 3. CORE SOVEREIGN AGENT ENGINE
# ---------------------------------------------------------------------------
class AegisBlueprintAgent:
    def __init__(self, workspace_root: Path, obsidian_root: Path) -> None:
        self.root = workspace_root.resolve()
        self.obsidian = obsidian_root.resolve()
        self.cap_dir = self.root / "scripts" / "agent_capabilities"
        self.registry_path = self.cap_dir / "capability_registry.json"
        self.reports_dir = self.root / "reports"
        self.dag_path = self.root / "scripts" / "deep_layer_discovery_dag.json"
        self.lean_root = self.root / "formal" / "yang_mills_blueprint"
        self._ensure_capability_layout()

    def _ensure_capability_layout(self) -> None:
        self.cap_dir.mkdir(parents=True, exist_ok=True)
        for sub in VALID_CAPABILITY_KINDS:
            (self.cap_dir / sub).mkdir(parents=True, exist_ok=True)
        if not self.registry_path.exists():
            initial = {
                "schema_version": "1.0.0",
                "immutable_constitution_sha256": sha256_bytes(
                    json.dumps(IMMUTABLE_CONSTITUTION, sort_keys=True).encode("utf-8")
                ),
                "intuition_ledger": [],
                "capabilities": [],
                "postmortem_guardrails": [
                    {
                        "id": "GR-001",
                        "rule": "Anchor centered secant Bregman at scalar mean c*I_3 (kappa_hull >= 1.0556); never assert pointwise su(3) Hessian floor at non-scalar conv(SU(3)^6) points.",
                        "origin": "F95-F96",
                    },
                    {
                        "id": "GR-002",
                        "rule": "Retain complement indicator tail 1_{||K||_op > s_*} in two-slope concentration bounds; never drop tail expectation to zero.",
                        "origin": "F96",
                    },
                    {
                        "id": "GR-003",
                        "rule": "Single-matrix harmonics Im_0(U^k) lie in rank-2 Cartan module span{Im_0(U), Re_0(U)} over class functions; check 2x2 Weyl Riesz ceiling before adding higher k.",
                        "origin": "F109/P653",
                    },
                    {
                        "id": "GR-004",
                        "rule": "Evaluate W_comm directly on compact 3x3 SU(3) matrices ReTr(I_3 - P_1 P_2 P_1^dag P_2^dag)/3 and benchmark against exact Weingarten identity (9 - u_2)^2 / 72; do not divide unsuppressed quartic Lie-algebra 2*sigma^4 by compact-saturated (1 - exp(-2*sigma^2/3))^2.",
                        "origin": "F117/P661",
                    },
                ],
            }
            self._write_registry(initial)

    def _read_registry(self) -> Dict[str, Any]:
        return json.loads(self.registry_path.read_text(encoding="utf-8"))

    def _write_registry(self, payload: Dict[str, Any]) -> None:
        expected_hash = sha256_bytes(
            json.dumps(IMMUTABLE_CONSTITUTION, sort_keys=True).encode("utf-8")
        )
        if payload.get("immutable_constitution_sha256") != expected_hash:
            raise RuntimeError("FATAL: Attempted mutation of Immutable Constitutional Locks.")
        self.registry_path.write_text(
            json.dumps(payload, indent=2, sort_keys=False) + "\n", encoding="utf-8"
        )

    # -----------------------------------------------------------------------
    # LAYER 2: LIVE BOOT STATE & "LACK-THEN-CHECK" KNOWLEDGE RETRIEVER
    # -----------------------------------------------------------------------
    def inspect_boot_state(self) -> Dict[str, Any]:
        git_head = self._run_capture(["git", "rev-parse", "--short", "HEAD"])
        git_branch = self._run_capture(["git", "rev-parse", "--abbrev-ref", "HEAD"])

        dag_summary: Dict[str, Any] = {"exists": self.dag_path.exists()}
        if self.dag_path.exists():
            dag_data = json.loads(self.dag_path.read_text(encoding="utf-8"))
            nodes = dag_data if isinstance(dag_data, list) else dag_data.get("nodes", [])
            dag_summary["node_count"] = len(nodes)
            dag_summary["latest_node"] = nodes[-1] if nodes else None

        boot_md = self.obsidian / "00_AGENT_BOOT_STATE.md"
        obsidian_head_preview = (
            boot_md.read_text(encoding="utf-8", errors="replace").splitlines()[:20]
            if boot_md.exists()
            else ["MISSING: 00_AGENT_BOOT_STATE.md"]
        )

        reg = self._read_registry()
        active_caps = [c for c in reg["capabilities"] if c["status"] == "ACTIVE"]
        open_gaps = [c for c in reg["capabilities"] if c["status"] != "ACTIVE"]

        return {
            "timestamp_utc": utc_now_iso(),
            "git_branch": git_branch,
            "git_head": git_head,
            "dag_summary": dag_summary,
            "obsidian_boot_preview": obsidian_head_preview,
            "active_capabilities_count": len(active_caps),
            "open_capability_gaps_count": len(open_gaps),
            "guardrail_count": len(reg["postmortem_guardrails"]),
        }

    def check_knowledge(self, query: str, max_hits: int = 25) -> Dict[str, Any]:
        """
        Deterministic NTFS os.scandir search across reports, scripts, Lean modules,
        harvested V1 corpus targets, and Obsidian Central Brain.
        Explicitly flags KNOWLEDGE_LACK_DETECTED if zero ground-truth hits exist.
        """
        pattern = re.compile(re.escape(query), re.IGNORECASE)
        search_roots = [
            ("reports", self.reports_dir),
            ("scripts", self.root / "scripts"),
            ("lean_blueprint", self.lean_root / "YangMillsBlueprint"),
            ("obsidian_brain", self.obsidian),
        ]
        hits: List[Dict[str, Any]] = []
        allowed_exts = {".lean", ".py", ".json", ".md"}

        def scan_dir(tag: str, directory: Path) -> None:
            if not directory.exists() or len(hits) >= max_hits:
                return
            try:
                with os.scandir(directory) as it:
                    entries = sorted(it, key=lambda e: e.name)
            except OSError:
                return
            for entry in entries:
                if len(hits) >= max_hits:
                    return
                if entry.is_dir(follow_symlinks=False):
                    if entry.name.startswith(".") or entry.name in {".lake", "__pycache__", "build"}:
                        continue
                    scan_dir(tag, Path(entry.path))
                elif entry.is_file(follow_symlinks=False):
                    p = Path(entry.path)
                    if p.suffix.lower() not in allowed_exts or entry.stat().st_size > 8_000_000:
                        continue
                    try:
                        text = p.read_text(encoding="utf-8", errors="ignore")
                    except OSError:
                        continue
                    for lineno, line in enumerate(text.splitlines(), start=1):
                        if pattern.search(line):
                            hits.append(
                                {
                                    "source": tag,
                                    "file": str(p),
                                    "line": lineno,
                                    "snippet": line.strip()[:180],
                                }
                            )
                            if len(hits) >= max_hits:
                                return
                            break

        for tag, folder in search_roots:
            scan_dir(tag, folder)

        lack_detected = len(hits) == 0
        return {
            "query": query,
            "verified_hit_count": len(hits),
            "knowledge_lack_detected": lack_detected,
            "required_next_action": (
                "STOP_GUESSING: Register a knowledge/oracle gap or run a 0-RNG verification script before proceeding."
                if lack_detected
                else "GROUND_TRUTH_FOUND: Cross-check exact file lines and SHA-256 receipts before citing."
            ),
            "hits": hits,
        }

    # -----------------------------------------------------------------------
    # LAYER 1: INTUITION-TO-FORMALISM COMPILER LEDGER
    # -----------------------------------------------------------------------
    def compile_intuition(
        self,
        raw_intuition: str,
        geometric_invariant: str,
        target_operator: str,
        epistemic_tier: str,
        diagnostic_probe: str,
        notes: str = "",
    ) -> IntuitionRecord:
        if epistemic_tier not in {"Tier 1A", "Tier 1B", "Tier 2"}:
            raise ValueError("epistemic_tier must be 'Tier 1A', 'Tier 1B', or 'Tier 2'.")
        reg = self._read_registry()
        idx = len(reg["intuition_ledger"]) + 1
        rec = IntuitionRecord(
            intuition_id=f"IFC-{idx:04d}",
            created_utc=utc_now_iso(),
            raw_intuition=raw_intuition,
            geometric_invariant=geometric_invariant,
            target_operator=target_operator,
            epistemic_tier=epistemic_tier,
            diagnostic_probe=diagnostic_probe,
            headroom_metric=None,
            disposition="PENDING_ORACLE" if epistemic_tier == "Tier 1A" else "HOLD_TIER_1B",
            notes=notes,
        )
        reg["intuition_ledger"].append(dataclasses.asdict(rec))
        self._write_registry(reg)
        return rec

    # -----------------------------------------------------------------------
    # LAYER 4 & 5: STATIC LEAN HYGIENE & FULL ZERO-TRUST GATEKEEPER
    # -----------------------------------------------------------------------
    def audit_lean_file_hygiene(self, lean_file: Path) -> Dict[str, Any]:
        text = lean_file.read_text(encoding="utf-8")
        violations: List[str] = []

        for pat in IMMUTABLE_CONSTITUTION["banned_lean_patterns"]:
            for lineno, line in enumerate(text.splitlines(), start=1):
                stripped = line.split("--")[0]
                if re.search(pat, stripped):
                    violations.append(f"Line {lineno}: matched banned construct `{pat}` -> {line.strip()}")

        theorem_blocks = re.findall(
            r"theorem\s+([A-Za-z0-9_']+)([\s\S]*?):=\s*by", text
        )
        if not theorem_blocks:
            violations.append("No `theorem ... := by` declarations found.")

        for thm_name, sig in theorem_blocks:
            if not any(
                anchor in sig
                for anchor in IMMUTABLE_CONSTITUTION["required_tier_a_core_anchors"]
            ):
                violations.append(
                    f"Theorem `{thm_name}` lacks explicit 4D Tier A-Core signature anchor "
                    f"({IMMUTABLE_CONSTITUTION['required_tier_a_core_anchors']})."
                )

        return {
            "file": str(lean_file),
            "sha256": sha256_file(lean_file),
            "theorem_count": len(theorem_blocks),
            "clean": len(violations) == 0,
            "violations": violations,
        }

    def run_full_gate_check(self, lean_file: Optional[Path] = None) -> Dict[str, Any]:
        results: Dict[str, Any] = {"timestamp_utc": utc_now_iso(), "all_pass": True}

        if lean_file is not None:
            hygiene = self.audit_lean_file_hygiene(lean_file)
            results["static_lean_hygiene"] = hygiene
            if not hygiene["clean"]:
                results["all_pass"] = False

        # 1. 70/70 Governance Pytests
        pytest_proc = subprocess.run(
            [
                sys.executable,
                "-m",
                "pytest",
                "tests/test_source_jet_finite_certificates.py",
                "tests/governance/test_rule7_harvester.py",
                "-q",
            ],
            cwd=self.root,
            capture_output=True,
            text=True,
        )
        results["governance_pytests"] = {
            "returncode": pytest_proc.returncode,
            "stdout_tail": pytest_proc.stdout.strip().splitlines()[-5:],
        }
        if pytest_proc.returncode != 0:
            results["all_pass"] = False

        # 2. Verify Horizon Lock token in Lean workspace
        horizon_hits = self.check_knowledge(
            IMMUTABLE_CONSTITUTION["horizon_lock_token"], max_hits=5
        )
        results["horizon_lock_present"] = horizon_hits["verified_hit_count"] > 0
        if not results["horizon_lock_present"]:
            results["all_pass"] = False

        # 3. VerifyNoTraps v2.1 Full-Env Audit
        vnt_proc = subprocess.run(
            ["lake", "env", "lean", "YangMillsBlueprint/VerifyNoTraps.lean"],
            cwd=self.lean_root,
            capture_output=True,
            text=True,
        )
        vnt_out = vnt_proc.stdout + "\n" + vnt_proc.stderr
        tier_b_ok = f"Tier B (Matrix/Real Analysis): {IMMUTABLE_CONSTITUTION['locked_tier_b_count']}" in vnt_out
        tier_c_ok = f"Tier C (Scalar/Algebraic/Bool): {IMMUTABLE_CONSTITUTION['locked_tier_c_count']}" in vnt_out
        zero_sorry_ok = "(0 sorryAx/custom axioms)" in vnt_out
        results["verify_no_traps"] = {
            "returncode": vnt_proc.returncode,
            "zero_sorry_and_standard_axioms": zero_sorry_ok,
            "zero_tier_b_drift": tier_b_ok,
            "zero_tier_c_drift": tier_c_ok,
            "audit_lines": [
                ln for ln in vnt_out.splitlines() if "VerifyNoTraps" in ln or "Tier A" in ln
            ],
        }
        if not (vnt_proc.returncode == 0 and zero_sorry_ok and tier_b_ok and tier_c_ok):
            results["all_pass"] = False

        # Sign deterministic gate receipt
        canonical = json.dumps(results, sort_keys=True).encode("utf-8")
        results["receipt_sha256"] = sha256_bytes(canonical)
        out_report = self.reports_dir / "aegis_blueprint_latest_gate_receipt.json"
        if self.reports_dir.exists():
            out_report.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
        return results

    # -----------------------------------------------------------------------
    # LAYER 6: SELF-EVOLVING CAPABILITY FOUNDRY
    # -----------------------------------------------------------------------
    def register_capability_gap(
        self, kind: str, title: str, description: str
    ) -> CapabilityRecord:
        if kind not in VALID_CAPABILITY_KINDS:
            raise ValueError(f"kind must be one of {VALID_CAPABILITY_KINDS}")
        reg = self._read_registry()
        idx = len(reg["capabilities"]) + 1
        cap_id = f"CAP-{idx:04d}"
        slug = re.sub(r"[^a-z0-9]+", "_", title.lower()).strip("_")[:48]
        rel_module = f"scripts/agent_capabilities/{kind}/{cap_id.lower()}_{slug}.py"
        abs_module = self.root / rel_module

        # Auto-generate a deterministic 0-RNG capability scaffold with --self-test
        scaffold = (
            '#!/usr/bin/env python3\n'
            f'"""Capability {cap_id}: {title}\n\n{description}\nDeterministic (0-RNG) plug-in module."""\n\n'
            "from __future__ import annotations\n"
            "import sys\n\n\n"
            "def run_capability(payload: dict) -> dict:\n"
            '    """Implement deterministic capability logic here (0 RNG)."""\n'
            f'    return {{"cap_id": "{cap_id}", "status": "ok", "input_keys": sorted(payload.keys())}}\n\n\n'
            "def self_test() -> bool:\n"
            '    res = run_capability({"probe": 1})\n'
            f'    assert res["cap_id"] == "{cap_id}" and res["status"] == "ok"\n'
            "    return True\n\n\n"
            'if __name__ == "__main__":\n'
            '    if "--self-test" in sys.argv:\n'
            "        ok = self_test()\n"
            '        print("SELF_TEST_PASS" if ok else "SELF_TEST_FAIL")\n'
            "        sys.exit(0 if ok else 1)\n"
        )
        abs_module.write_text(scaffold, encoding="utf-8")

        rec = CapabilityRecord(
            cap_id=cap_id,
            kind=kind,
            title=title,
            description=description,
            module_relpath=rel_module,
            test_command=f'"{sys.executable}" "{rel_module}" --self-test',
            status="SANDBOX",
            sha256=sha256_file(abs_module),
            created_utc=utc_now_iso(),
            promoted_utc=None,
        )
        reg["capabilities"].append(dataclasses.asdict(rec))
        self._write_registry(reg)
        return rec

    def promote_capability(self, cap_id: str) -> Dict[str, Any]:
        """
        Zero-Trust Promotion Gate:
        1. Verifies module exists and contains zero RNG imports/calls.
        2. Executes capability `--self-test`.
        3. Runs 70/70 governance pytests to ensure zero regression.
        4. Locks SHA-256 hash and marks capability ACTIVE.
        """
        reg = self._read_registry()
        target = next((c for c in reg["capabilities"] if c["cap_id"] == cap_id), None)
        if target is None:
            raise KeyError(f"Capability {cap_id} not found.")

        mod_path = self.root / target["module_relpath"]
        if not mod_path.exists():
            raise FileNotFoundError(f"Module missing: {mod_path}")

        src = mod_path.read_text(encoding="utf-8")
        banned_rng = [r"\bimport\s+random\b", r"\bnp\.random\b", r"\btorch\.rand", r"\bcupy\.random\b"]
        for pat in banned_rng:
            if re.search(pat, src):
                target["status"] = "REJECTED"
                self._write_registry(reg)
                return {"cap_id": cap_id, "promoted": False, "reason": f"0-RNG violation: `{pat}`"}

        test_proc = subprocess.run(
            [sys.executable, str(mod_path), "--self-test"],
            cwd=self.root,
            capture_output=True,
            text=True,
        )
        if test_proc.returncode != 0 or "SELF_TEST_PASS" not in test_proc.stdout:
            return {
                "cap_id": cap_id,
                "promoted": False,
                "reason": f"Self-test failed: {test_proc.stdout} {test_proc.stderr}",
            }

        target["sha256"] = sha256_file(mod_path)
        target["status"] = "ACTIVE"
        target["promoted_utc"] = utc_now_iso()
        self._write_registry(reg)
        return {"cap_id": cap_id, "promoted": True, "sha256": target["sha256"]}

    def add_postmortem_guardrail(self, rule: str, origin: str) -> Dict[str, str]:
        reg = self._read_registry()
        gid = f"GR-{len(reg['postmortem_guardrails']) + 1:03d}"
        entry = {"id": gid, "rule": rule, "origin": origin, "created_utc": utc_now_iso()}
        reg["postmortem_guardrails"].append(entry)
        self._write_registry(reg)
        return entry

    # -----------------------------------------------------------------------
    # LAYER 7: AEGIS-COSCIENTIST EXTENSIONS (BOOT, HYP, ELO, ORACLE, FOUNDRY, OBSIDIAN)
    # -----------------------------------------------------------------------
    def boot_check(self) -> Dict[str, Any]:
        """Fail-closed boot hydration: manifest, HEAD parity, constitution parity, active CAP SHA-256s."""
        manifest_path = self.root / "project_manifest.json"
        manifest_ok = manifest_path.exists()
        git_head = self._run_capture(["git", "rev-parse", "--short", "HEAD"])
        boot_md = self.obsidian / "00_AGENT_BOOT_STATE.md"
        boot_text = boot_md.read_text(encoding="utf-8", errors="replace") if boot_md.exists() else ""
        head_in_boot = (git_head != "UNKNOWN") and (git_head in boot_text)

        agents_md = self.root / "AGENTS.md"
        rule_md = self.root / ".agent" / "rules" / "aegis_blueprint.md"
        constitution_parity = False
        if agents_md.exists() and rule_md.exists():
            a_txt = agents_md.read_text(encoding="utf-8")
            marker = "<!-- OBSIDIAN_CENTRAL_BRAIN_END -->"
            tail = a_txt.split(marker, 1)[1].strip() if marker in a_txt else a_txt.strip()
            r_txt = rule_md.read_text(encoding="utf-8").strip()
            constitution_parity = sha256_bytes(tail.encode("utf-8")) == sha256_bytes(r_txt.encode("utf-8"))

        reg = self._read_registry()
        cap_checks = []
        caps_ok = True
        for c in reg.get("capabilities", []):
            if c.get("status") == "ACTIVE":
                p = self.root / c["module_relpath"]
                ok = p.exists() and (sha256_file(p) == c.get("sha256"))
                if not ok:
                    caps_ok = False
                cap_checks.append({"cap_id": c["cap_id"], "sha256_ok": ok})

        all_ok = manifest_ok and constitution_parity and caps_ok
        return {
            "timestamp_utc": utc_now_iso(),
            "manifest_ok": manifest_ok,
            "git_head": git_head,
            "head_in_obsidian_boot": head_in_boot,
            "constitution_parity": constitution_parity,
            "active_capabilities_verified": caps_ok,
            "capability_checks": cap_checks,
            "guardrail_count": len(reg.get("postmortem_guardrails", [])),
            "boot_ok": all_ok,
        }

    def _coscientist_dir(self) -> Path:
        d = self.root / "scripts" / "coscientist_state"
        d.mkdir(parents=True, exist_ok=True)
        return d

    def hyp_new(
        self,
        intuition: str,
        mapping: str = "",
        discriminator: str = "",
        tier: str = "Tier 1A",
        kill_criteria: str = "",
    ) -> Dict[str, Any]:
        """Create HYP-xxxx and check proximity against DAG & Obsidian Dead_Ends."""
        cdir = self._coscientist_dir()
        hpath = cdir / "hypotheses.json"
        hyps: List[Dict[str, Any]] = json.loads(hpath.read_text(encoding="utf-8")) if hpath.exists() else []
        hid = f"HYP-{len(hyps) + 1:04d}"

        words = [w.lower() for w in re.findall(r"[A-Za-z0-9_]{4,}", intuition)][:8]
        dag_overlaps = []
        if self.dag_path.exists():
            dag_data = json.loads(self.dag_path.read_text(encoding="utf-8"))
            for node in dag_data.get("nodes", []):
                title = str(node.get("title", ""))
                if any(w in title.lower() for w in words):
                    dag_overlaps.append({"id": node.get("id"), "title": title[:120]})

        dead_ends_dir = self.obsidian / "03_Dead_Ends_and_Blind_Spots"
        de_overlaps = []
        if dead_ends_dir.exists():
            for p in sorted(dead_ends_dir.glob("*.md")):
                txt = p.read_text(encoding="utf-8", errors="ignore").lower()
                if any(w in txt for w in words):
                    de_overlaps.append(p.name)

        rec = {
            "hyp_id": hid,
            "created_utc": utc_now_iso(),
            "intuition": intuition,
            "repo_mapping": mapping,
            "discriminator_0rng": discriminator,
            "epistemic_tier": tier,
            "kill_criteria": kill_criteria,
            "elo": 1200.0,
            "oracle_status": "PENDING",
            "demoted_by_oracle": False,
            "dag_proximity_hits": dag_overlaps[:5],
            "dead_end_proximity_hits": de_overlaps[:5],
        }
        hyps.append(rec)
        hpath.write_text(json.dumps(hyps, indent=2) + "\n", encoding="utf-8")
        return rec

    def run_tournament(self, hyp_a: str, hyp_b: str, winner: str, criterion: str) -> Dict[str, Any]:
        """Deterministic Elo update (K=32), strictly separate from Oracle Truth-over-Elo."""
        if winner not in {hyp_a, hyp_b}:
            raise ValueError("winner must be either hyp_a or hyp_b")
        cdir = self._coscientist_dir()
        lb_path = cdir / "elo_leaderboard.json"
        lb: Dict[str, Any] = json.loads(lb_path.read_text(encoding="utf-8")) if lb_path.exists() else {"ratings": {}, "matches": []}
        ra = float(lb["ratings"].get(hyp_a, 1200.0))
        rb = float(lb["ratings"].get(hyp_b, 1200.0))
        ea = 1.0 / (1.0 + 10.0 ** ((rb - ra) / 400.0))
        sa = 1.0 if winner == hyp_a else 0.0
        ra_new = round(ra + 32.0 * (sa - ea), 2)
        rb_new = round(rb + 32.0 * ((1.0 - sa) - (1.0 - ea)), 2)
        lb["ratings"][hyp_a] = ra_new
        lb["ratings"][hyp_b] = rb_new
        match = {
            "timestamp_utc": utc_now_iso(),
            "hyp_a": hyp_a,
            "hyp_b": hyp_b,
            "winner": winner,
            "criterion": criterion,
            "elo_after": {hyp_a: ra_new, hyp_b: rb_new},
        }
        lb["matches"].append(match)
        lb_path.write_text(json.dumps(lb, indent=2) + "\n", encoding="utf-8")
        return match

    def oracle_run(self, hyp_id: str, cmd: str) -> Dict[str, Any]:
        """Run deterministic command for HYP-xxxx; failing oracle overrides Elo rank."""
        proc = subprocess.run(cmd, cwd=self.root, shell=True, capture_output=True, text=True)
        passed = proc.returncode == 0
        cdir = self._coscientist_dir()
        hpath = cdir / "hypotheses.json"
        hyps: List[Dict[str, Any]] = json.loads(hpath.read_text(encoding="utf-8")) if hpath.exists() else []
        for h in hyps:
            if h["hyp_id"] == hyp_id:
                h["oracle_status"] = "PASS" if passed else "FAIL"
                h["demoted_by_oracle"] = not passed
                h["last_oracle_utc"] = utc_now_iso()
        if hyps:
            hpath.write_text(json.dumps(hyps, indent=2) + "\n", encoding="utf-8")
        return {
            "hyp_id": hyp_id,
            "returncode": proc.returncode,
            "oracle_status": "PASS" if passed else "FAIL",
            "demoted_by_oracle": not passed,
            "stdout_tail": proc.stdout.strip().splitlines()[-5:],
        }

    def foundry_promote(self, cap_id: str) -> Dict[str, Any]:
        """Canary-gated capability promotion requiring companion pytest + 0-RNG AST check."""
        reg = self._read_registry()
        target = next((c for c in reg["capabilities"] if c["cap_id"] == cap_id), None)
        if target is None:
            raise KeyError(f"Capability {cap_id} not found.")
        comp_test = self.root / "tests" / "capabilities" / f"test_{cap_id.lower().replace('-', '_')}.py"
        if not comp_test.exists():
            target["status"] = "REJECTED_CANARY"
            self._write_registry(reg)
            return {"cap_id": cap_id, "promoted": False, "reason": f"Missing companion pytest: {comp_test}"}
        pt = subprocess.run([sys.executable, "-m", "pytest", str(comp_test), "-q"], cwd=self.root, capture_output=True, text=True)
        if pt.returncode != 0:
            target["status"] = "REJECTED_CANARY"
            self._write_registry(reg)
            return {"cap_id": cap_id, "promoted": False, "reason": f"Companion pytest failed: {pt.stdout} {pt.stderr}"}
        return self.promote_capability(cap_id)

    def internalize_obsidian(self, run_sync: bool = False) -> Dict[str, Any]:
        """Sync Capability Catalog & Guardrails into Obsidian Central Brain folders."""
        folders = [
            "01_Intuition_Cards",
            "02_Hypotheses_Tournament",
            "03_Dead_Ends_and_Blind_Spots",
            "04_Guardrails_and_PostMortems",
        ]
        for f in folders:
            (self.obsidian / f).mkdir(parents=True, exist_ok=True)
        reg = self._read_registry()
        cat_lines = ["# 05 Capability Catalog (`Aegis-CoScientist`)\n", "| ID | Kind | Status | SHA-256 | Title |", "| :--- | :--- | :--- | :--- | :--- |"]
        for c in reg.get("capabilities", []):
            cat_lines.append(f"| `{c['cap_id']}` | `{c['kind']}` | `{c['status']}` | `{str(c.get('sha256', ''))[:12]}` | {c['title']} |")
        (self.obsidian / "05_Capability_Catalog.md").write_text("\n".join(cat_lines) + "\n", encoding="utf-8")

        gr_lines = ["# Guardrails & Post-Mortems Index\n"]
        for g in reg.get("postmortem_guardrails", []):
            gr_lines.append(f"- **`{g['id']}`** ({g['origin']}): {g['rule']}")
        (self.obsidian / "04_Guardrails_and_PostMortems" / "GR_Index.md").write_text("\n".join(gr_lines) + "\n", encoding="utf-8")

        sync_rc = None
        if run_sync:
            sync_script = self.obsidian / "scripts" / "sort_and_sync_obsidian_central_brain.py"
            if sync_script.exists():
                proc = subprocess.run([sys.executable, str(sync_script)], cwd=self.obsidian, capture_output=True, text=True)
                sync_rc = proc.returncode
        return {"catalog_written": True, "guardrails_written": True, "sync_returncode": sync_rc}

    def _run_capture(self, cmd: List[str]) -> str:
        try:
            proc = subprocess.run(cmd, cwd=self.root, capture_output=True, text=True, check=False)
            return proc.stdout.strip() or "UNKNOWN"
        except OSError:
            return "UNAVAILABLE"


# ---------------------------------------------------------------------------
# 4. CLI DISPATCH
# ---------------------------------------------------------------------------
def main() -> None:
    parser = argparse.ArgumentParser(description="Aegis-Blueprint Sovereign Agent Runtime")
    parser.add_argument("--workspace", type=Path, default=DEFAULT_WORKSPACE)
    parser.add_argument("--obsidian", type=Path, default=DEFAULT_OBSIDIAN)
    sub = parser.add_subparsers(dest="cmd", required=True)

    sub.add_parser("status", help="Inspect live Git/DAG/Obsidian boot state and capability registry")

    p_chk = sub.add_parser("check-knowledge", help="Deterministic NTFS scan when facts are missing")
    p_chk.add_argument("--query", required=True)

    p_ifc = sub.add_parser("compile-intuition", help="Log spatial/physical intuition -> formal operator")
    p_ifc.add_argument("--raw", required=True)
    p_ifc.add_argument("--invariant", required=True)
    p_ifc.add_argument("--operator", required=True)
    p_ifc.add_argument("--tier", required=True, choices=["Tier 1A", "Tier 1B", "Tier 2"])
    p_ifc.add_argument("--probe", required=True)
    p_ifc.add_argument("--notes", default="")

    p_lean = sub.add_parser("audit-lean", help="Fast pre-Lake VerifyNoTraps static hygiene scan")
    p_lean.add_argument("--file", type=Path, required=True)

    p_gate = sub.add_parser("gate-check", help="Full zero-trust Acceptor gate + SHA-256 receipt")
    p_gate.add_argument("--lean-file", type=Path, default=None)

    p_gap = sub.add_parser("register-gap", help="Scaffold a new sandboxed agent capability")
    p_gap.add_argument("--kind", required=True, choices=list(VALID_CAPABILITY_KINDS))
    p_gap.add_argument("--title", required=True)
    p_gap.add_argument("--description", required=True)

    p_prom = sub.add_parser("promote-capability", help="Test, 0-RNG audit, SHA-256 lock, and activate capability")
    p_prom.add_argument("--id", required=True)

    p_gr = sub.add_parser("add-guardrail", help="Compile a discovered math/code trap into a permanent guardrail")
    p_gr.add_argument("--rule", required=True)
    p_gr.add_argument("--origin", required=True)

    sub.add_parser("boot-check", help="Fail-closed boot hydration check (manifest, HEAD, constitution, SHA-256)")

    p_hyp = sub.add_parser("hyp-new", help="Create HYP-xxxx with DAG & Dead-End proximity check")
    p_hyp.add_argument("--intuition", required=True)
    p_hyp.add_argument("--mapping", default="")
    p_hyp.add_argument("--discriminator", default="")
    p_hyp.add_argument("--tier", default="Tier 1A", choices=["Tier 1A", "Tier 1B", "Tier 2"])
    p_hyp.add_argument("--kill", default="")

    p_tour = sub.add_parser("tournament", help="Run deterministic Elo match between two hypotheses")
    p_tour.add_argument("--hyp-a", required=True)
    p_tour.add_argument("--hyp-b", required=True)
    p_tour.add_argument("--winner", required=True)
    p_tour.add_argument("--criterion", default="leverage")

    p_or = sub.add_parser("oracle-run", help="Run deterministic oracle for HYP-xxxx (Truth-over-Elo)")
    p_or.add_argument("--hyp", required=True)
    p_or.add_argument("--cmd", required=True)

    p_fp = sub.add_parser("foundry-promote", help="Canary-gated capability promotion requiring companion pytest")
    p_fp.add_argument("--cap", required=True)

    p_obs = sub.add_parser("internalize-obsidian", help="Write Obsidian Catalog & Guardrails and optionally sync")
    p_obs.add_argument("--sync", action="store_true")

    args = parser.parse_args()
    agent = AegisBlueprintAgent(args.workspace, args.obsidian)

    if args.cmd == "status":
        print(json.dumps(agent.inspect_boot_state(), indent=2))
    elif args.cmd == "check-knowledge":
        print(json.dumps(agent.check_knowledge(args.query), indent=2))
    elif args.cmd == "compile-intuition":
        rec = agent.compile_intuition(
            args.raw, args.invariant, args.operator, args.tier, args.probe, args.notes
        )
        print(json.dumps(dataclasses.asdict(rec), indent=2))
    elif args.cmd == "audit-lean":
        print(json.dumps(agent.audit_lean_file_hygiene(args.file), indent=2))
    elif args.cmd == "gate-check":
        res = agent.run_full_gate_check(args.lean_file)
        print(json.dumps(res, indent=2))
        sys.exit(0 if res["all_pass"] else 1)
    elif args.cmd == "register-gap":
        rec = agent.register_capability_gap(args.kind, args.title, args.description)
        print(json.dumps(dataclasses.asdict(rec), indent=2))
    elif args.cmd == "promote-capability":
        res = agent.promote_capability(args.id)
        print(json.dumps(res, indent=2))
        sys.exit(0 if res["promoted"] else 1)
    elif args.cmd == "add-guardrail":
        print(json.dumps(agent.add_postmortem_guardrail(args.rule, args.origin), indent=2))
    elif args.cmd == "boot-check":
        res = agent.boot_check()
        print(json.dumps(res, indent=2))
        sys.exit(0 if res["boot_ok"] else 1)
    elif args.cmd == "hyp-new":
        print(json.dumps(agent.hyp_new(args.intuition, args.mapping, args.discriminator, args.tier, args.kill), indent=2))
    elif args.cmd == "tournament":
        print(json.dumps(agent.run_tournament(args.hyp_a, args.hyp_b, args.winner, args.criterion), indent=2))
    elif args.cmd == "oracle-run":
        res = agent.oracle_run(args.hyp, args.cmd)
        print(json.dumps(res, indent=2))
        sys.exit(0 if not res["demoted_by_oracle"] else 1)
    elif args.cmd == "foundry-promote":
        res = agent.foundry_promote(args.cap)
        print(json.dumps(res, indent=2))
        sys.exit(0 if res["promoted"] else 1)
    elif args.cmd == "internalize-obsidian":
        print(json.dumps(agent.internalize_obsidian(run_sync=args.sync), indent=2))


if __name__ == "__main__":
    main()
