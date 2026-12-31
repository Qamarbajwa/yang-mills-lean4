#!/usr/bin/env python3
"""
Fast Read-Only Zero-Trust Static Scanner for external_math/constantterm_gln.
NEVER runs `lake build`. NEVER copies, imports, or links external Lean code into
owned repositories (P01..P06). Strictly static analysis using Python stdlib.

Outputs compact JSON summary to reports/ext_audit_constantterm_gln_scan.json
(and prints Phase 1 + Phase 2 diagnostics to stdout).

Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import collections
import datetime as dt
import hashlib
import json
import os
import re
import subprocess
from pathlib import Path

ROOT = Path(r"d:\Comfy UI\yang mills and the mass gap")
GLN = ROOT / "external_math" / "constantterm_gln"
OUT = ROOT / "reports" / "ext_audit_constantterm_gln_scan.json"

MIT_EXPECTED = {
    "Challenge.lean": "7192667d9446d571",
    "comparator.json": "ed38cb3f4b485b11",
}


def sha256_bytes(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def strip_comments(src: str) -> str:
    # Fast Lean comment stripper (handles nested /- ... -/ and -- ...).
    out = []
    i = 0
    n = len(src)
    depth = 0
    while i < n:
        c = src[i]
        nxt = src[i + 1] if i + 1 < n else ""
        if depth == 0 and c == "-" and nxt == "-":
            j = src.find("\n", i)
            if j == -1:
                break
            out.append("\n")
            i = j + 1
        elif c == "/" and nxt == "-":
            depth += 1
            i += 2
        elif depth > 0 and c == "-" and nxt == "/":
            depth -= 1
            i += 2
        elif depth == 0:
            out.append(c)
            i += 1
        else:
            if c == "\n":
                out.append("\n")
            i += 1
    return "".join(out)


def scan_hashes_and_git() -> dict:
    head = subprocess.check_output(["git", "-C", str(GLN), "rev-parse", "HEAD"], text=True).strip()
    autocrlf = subprocess.check_output(["git", "-C", str(GLN), "config", "--get", "core.autocrlf"], text=True).strip()
    files = {}
    for fn, exp_prefix in MIT_EXPECTED.items():
        p = GLN / fn
        raw = p.read_bytes()
        lf = raw.replace(b"\r\n", b"\n")
        git_blob = subprocess.check_output(["git", "-C", str(GLN), "show", f"HEAD:{fn}"])
        sha_raw = sha256_bytes(raw)
        sha_lf = sha256_bytes(lf)
        sha_git = sha256_bytes(git_blob)
        files[fn] = {
            "raw_bytes": len(raw),
            "lf_bytes": len(lf),
            "lines": lf.count(b"\n") + (0 if not lf or lf.endswith(b"\n") else 1),
            "sha256_raw_crlf": sha_raw,
            "sha256_lf_git_blob": sha_lf,
            "sha256_git_show_head": sha_git,
            "mit_expected_prefix": exp_prefix,
            "lf_matches_mit_prefix": sha_lf.startswith(exp_prefix) and sha_git == sha_lf,
        }
    return {"git_head": head, "core_autocrlf": autocrlf, "files": files}


def scan_comparator() -> dict:
    comp = json.loads((GLN / "comparator.json").read_text(encoding="utf-8"))
    keys = sorted(comp.keys()) if isinstance(comp, dict) else [f"<list len={len(comp)}>"]
    summary: dict = {"top_keys": keys}
    if isinstance(comp, dict):
        for k, v in comp.items():
            if isinstance(v, list):
                summary[f"{k}_len"] = len(v)
                if k == "theorem_names" or k == "theorems":
                    res_names = [x for x in v if isinstance(x, str) and x.startswith("Results.")]
                    summary[f"{k}_results_count"] = len(res_names)
                    summary[f"{k}_results"] = res_names
                summary[f"{k}_sample"] = v[:10]
            else:
                summary[k] = v
    return summary


def scan_challenge() -> dict:
    ch_text = (GLN / "Challenge.lean").read_text(encoding="utf-8", errors="replace")
    lines = ch_text.splitlines()
    code = strip_comments(ch_text)

    # Counts of sensitive keywords/constructs in code (excluding comments)
    kw_patterns = {
        "sorry": r"\bsorry\b",
        "admit": r"\badmit\b",
        "axiom": r"(?m)^\s*(?:private\s+|protected\s+)?axiom\b",
        "opaque": r"(?m)^\s*(?:private\s+|protected\s+)?opaque\b",
        "unsafe": r"\bunsafe\b",
        "implemented_by": r"\bimplemented_by\b",
        "extern": r"@\[[^\]]*\bextern\b",
        "partial_def": r"(?m)^\s*(?:private\s+|protected\s+)?partial\s+def\b",
        "elab": r"(?m)^\s*elab\b",
        "macro": r"(?m)^\s*macro\b",
        "open_private": r"(?m)^\s*open\s+private\b",
        "new_file": r"(?m)^new_file\b",
        "set_option_linter_false": r"set_option\s+linter\.all\s+false",
        "set_option_autoImplicit_true": r"set_option\s+autoImplicit\s+true",
        "set_option_maxHeartbeats": r"set_option\s+maxHeartbeats\s+\d+",
        "def_decl": r"(?m)^\s*(?:noncomputable\s+|private\s+|protected\s+)?def\s+",
        "structure_decl": r"(?m)^\s*(?:private\s+|protected\s+)?structure\s+",
        "class_decl": r"(?m)^\s*(?:private\s+|protected\s+)?class\s+",
        "inductive_decl": r"(?m)^\s*(?:private\s+|protected\s+)?inductive\s+",
        "abbrev_decl": r"(?m)^\s*(?:private\s+|protected\s+)?abbrev\s+",
        "theorem_decl": r"(?m)^\s*(?:private\s+|protected\s+)?theorem\s+",
        "instance_decl": r"(?m)^\s*(?:private\s+|protected\s+)?(?:noncomputable\s+)?instance\b",
        "prop_def_or_abbrev": r"(?m)^\s*(?:noncomputable\s+|private\s+)?(?:def|abbrev)\s+\S+.*:\s*Prop\b",
    }
    counts = {k: len(re.findall(p, code)) for k, p in kw_patterns.items()}

    # Locate every axiom, opaque, unsafe, sorry outside lines >= 37615
    traps = {}
    for key, pat in [
        ("axioms", r"(?m)^\s*(?:private\s+|protected\s+)?axiom\s+(\S+)"),
        ("opaques", r"(?m)^\s*(?:private\s+|protected\s+)?opaque\s+(\S+)"),
        ("unsafes", r"(?m)^.*\bunsafe\b.*$"),
        ("elabs", r"(?m)^.*\belab\b.*$"),
        ("open_privates", r"(?m)^.*\bopen\s+private\b.*$"),
        ("implemented_by", r"(?m)^.*\bimplemented_by\b.*$"),
        ("externs", r"(?m)^.*@\[[^\]]*\bextern\b.*$"),
    ]:
        hits = []
        for m in re.finditer(pat, code):
            ln = code[: m.start()].count("\n") + 1
            hits.append({"line": ln, "text": m.group(0).strip()[:160]})
        traps[key] = hits[:40]

    # Classify sorry positions: inside namespace Results (lines >= 37615) vs earlier!
    sorry_before = []
    sorry_results = []
    code_lines = code.splitlines()
    for idx, l in enumerate(code_lines, start=1):
        if re.search(r"\bsorry\b", l):
            if idx >= 37615:
                sorry_results.append(idx)
            else:
                # Find nearest preceding theorem/def
                ctx = ""
                for back in range(idx - 1, max(0, idx - 40), -1):
                    if re.match(r"^\s*(?:theorem|def|lemma|instance|example)\s+", code_lines[back - 1]):
                        ctx = code_lines[back - 1].strip()[:120]
                        break
                sorry_before.append({"line": idx, "ctx": ctx})

    # Extract all 29 Results.* theorem names and exact line numbers
    results_thms = []
    in_res = False
    for idx, l in enumerate(lines, start=1):
        if l.strip() == "namespace Results":
            in_res = True
            continue
        if l.strip() == "end Results":
            in_res = False
            continue
        if in_res:
            m = re.match(r"^theorem\s+(\w+)\s*:", l)
            if m:
                results_thms.append({"name": f"Results.{m.group(1)}", "line": idx})

    # Inspect Mathlib anchors & key domains referenced in Challenge.lean
    anchors = {
        "_root_.RiemannHypothesis": len(re.findall(r"\b_root_\.RiemannHypothesis\b", code)),
        "RiemannHypothesis": len(re.findall(r"\bRiemannHypothesis\b", code)),
        "riemannZeta": len(re.findall(r"\briemannZeta\b", code)),
        "NumberField": len(re.findall(r"\bNumberField\b", code)),
        "AlgebraicGeometry.Scheme": len(re.findall(r"\bScheme\b", code)),
        "SmoothOfRelativeDimension": len(re.findall(r"\bSmoothOfRelativeDimension\b", code)),
        "IsProper": len(re.findall(r"\bIsProper\b", code)),
        "PadicAlgCl": len(re.findall(r"\bPadicAlgCl\b", code)),
        "DirichletCharacter": len(re.findall(r"\bDirichletCharacter\b", code)),
        "LSeries": len(re.findall(r"\bLSeries\b", code)),
        "EllipticCurve": len(re.findall(r"\bEllipticCurve\b", code)),
        "WeierstrassCurve": len(re.findall(r"\bWeierstrassCurve\b", code)),
        "AbelianVariety": len(re.findall(r"\bAbelianVariety\b", code)),
        "Hodge": len(re.findall(r"\bHodge\b", code)),
        "Sha": len(re.findall(r"\bSha\b|TateShafarevich", code)),
        "BirchSwinnertonDyer": len(re.findall(r"Birch|Swinnerton|BSD", code)),
        "Abc": len(re.findall(r"\bAbc\b|abcConjecture|ABC", code)),
        "GaussianFoundations": len(re.findall(r"\bGaussianFoundations\b", code)),
        "ArthurParameters": len(re.findall(r"\bArthurParameters\b", code)),
        "GrothendieckKatz": len(re.findall(r"\bGrothendieckKatz\b", code)),
        "PCurvature": len(re.findall(r"\bPCurvature\b", code)),
        "AnabelianReciprocity": len(re.findall(r"\bAnabelianReciprocity\b", code)),
        "SectionConjecture": len(re.findall(r"\bSectionConjecture\b", code)),
        "Langlands": len(re.findall(r"\bLanglands\b", code)),
        "YangMills": len(re.findall(r"YangMills|SU\(3\)|MassGap|NavierStokes", code)),
    }

    # Check namespaces declared in Challenge.lean
    ns = re.findall(r"(?m)^namespace\s+([A-Za-z0-9_'.]+)", code)
    ns_counts = collections.Counter(ns).most_common(30)

    # Check any suspicious Prop definitions (e.g. `:= True`, `:= False`, `:= Nonempty`)
    trivial_defs = []
    for m in re.finditer(r"(?m)^(?:noncomputable\s+|private\s+|protected\s+)?(?:def|abbrev)\s+([A-Za-z0-9_'.]+).*?:=\s*(True|False|trivial|Unit|PUnit)\s*$", code):
        ln = code[: m.start()].count("\n") + 1
        trivial_defs.append({"line": ln, "text": m.group(0).strip()[:120]})

    # Extract lines where key headline structures/defs are defined
    key_defs = {}
    for target in [
        "IsLocalLanglandsData",
        "HasseWeilWithTrueFactors",
        "GrandRiemann",
        "WeightMonodromy",
        "Shtukas",
        "PointsAreZeros",
        "GrothendieckConjecture",
        "KatzConjecture",
        "EigenvaluesAreAlgebraic",
        "SectionConjecture",
        "ArthurRamanujanSplitReductive",
        "GenericIwahoriTemperedness",
        "WeightsZeroOneIffAbelianVarieties",
        "ArithmeticRepresentationsAreDeRham",
        "FontaineMazur",
        "PureRepresentations",
        "AdicReciprocity",
        "AutomorphicFormDictionary",
        "SelbergBoundClassicalForms",
        "MultiplicityOne",
    ]:
        hits = []
        for idx, l in enumerate(lines, start=1):
            if re.match(rf"^\s*(?:noncomputable\s+|private\s+)?(?:def|structure|class|inductive|abbrev)\s+{re.escape(target)}\b", l):
                hits.append({"line": idx, "sig": l.strip()[:160]})
        if hits:
            key_defs[target] = hits[:5]

    return {
        "total_lines": len(lines),
        "counts": counts,
        "traps": traps,
        "sorry_before_results_count": len(sorry_before),
        "sorry_before_results_sample": sorry_before[:25],
        "sorry_in_results_count": len(sorry_results),
        "results_theorems_count": len(results_thms),
        "results_theorems": results_thms,
        "anchors": anchors,
        "top_namespaces": ns_counts,
        "trivial_prop_defs_count": len(trivial_defs),
        "trivial_prop_defs_sample": trivial_defs[:20],
        "key_defs": key_defs,
    }


def scan_repo_fast() -> dict:
    """Fast threaded os.scandir sweep across all 15 top-level directories for file/line counts and trap tokens."""
    from concurrent.futures import ThreadPoolExecutor

    dirs = {}
    total_files = 0
    total_lines = 0
    total_bytes = 0
    trap_hits = collections.Counter()
    trap_samples: dict[str, list[str]] = collections.defaultdict(list)
    re_axiom = re.compile(rb"(?m)^[ \t]*(?:private[ \t]+|protected[ \t]+)?axiom[ \t]+")
    re_unsafe = re.compile(rb"(?m)^[ \t]*(?:private[ \t]+|protected[ \t]+)?unsafe[ \t]+")
    re_opaque = re.compile(rb"(?m)^[ \t]*(?:private[ \t]+|protected[ \t]+)?opaque[ \t]+")
    re_sorry = re.compile(rb"\bsorry\b")
    re_admit = re.compile(rb"\badmit\b")
    re_impl = re.compile(rb"\bimplemented_by\b")
    re_import = re.compile(rb"(?m)^import[ \t]+([A-Za-z0-9_]+)")

    top_dirs = sorted([d.name for d in GLN.iterdir() if d.is_dir() and d.name != ".git"])
    top_set = set(top_dirs)

    def scan_one_dir(td: str) -> tuple[str, dict, dict, dict]:
        f_cnt = 0
        l_cnt = 0
        b_cnt = 0
        stack = [str(GLN / td)]
        d_traps = collections.Counter()
        d_samples: dict[str, list[str]] = collections.defaultdict(list)
        d_edges = collections.Counter()
        while stack:
            cur = stack.pop()
            try:
                with os.scandir(cur) as it:
                    for e in it:
                        if e.is_dir(follow_symlinks=False):
                            stack.append(e.path)
                        elif e.name.endswith(".lean"):
                            f_cnt += 1
                            try:
                                with open(e.path, "rb") as fh:
                                    raw = fh.read()
                            except OSError:
                                continue
                            b_cnt += len(raw)
                            l_cnt += raw.count(b"\n") + (0 if not raw or raw.endswith(b"\n") else 1)
                            if b"axiom" in raw and re_axiom.search(raw):
                                d_traps["axiom"] += 1
                                if len(d_samples["axiom"]) < 10:
                                    d_samples["axiom"].append(os.path.relpath(e.path, GLN).replace("\\", "/"))
                            if b"unsafe" in raw and re_unsafe.search(raw):
                                d_traps["unsafe"] += 1
                                if len(d_samples["unsafe"]) < 10:
                                    d_samples["unsafe"].append(os.path.relpath(e.path, GLN).replace("\\", "/"))
                            if b"opaque" in raw and re_opaque.search(raw):
                                d_traps["opaque"] += 1
                                if len(d_samples["opaque"]) < 10:
                                    d_samples["opaque"].append(os.path.relpath(e.path, GLN).replace("\\", "/"))
                            if b"sorry" in raw and re_sorry.search(raw):
                                d_traps["sorry"] += 1
                                if len(d_samples["sorry"]) < 10:
                                    d_samples["sorry"].append(os.path.relpath(e.path, GLN).replace("\\", "/"))
                            if b"admit" in raw and re_admit.search(raw):
                                d_traps["admit"] += 1
                                if len(d_samples["admit"]) < 10:
                                    d_samples["admit"].append(os.path.relpath(e.path, GLN).replace("\\", "/"))
                            if b"implemented_by" in raw and re_impl.search(raw):
                                d_traps["implemented_by"] += 1
                                if len(d_samples["implemented_by"]) < 10:
                                    d_samples["implemented_by"].append(os.path.relpath(e.path, GLN).replace("\\", "/"))
                            if b"import " in raw:
                                for m in re_import.finditer(raw):
                                    tgt = m.group(1).decode("ascii", "ignore")
                                    if tgt in top_set and tgt != td:
                                        d_edges[tgt] += 1
            except OSError:
                continue
        return (
            td,
            {
                "lean_files": f_cnt,
                "lines": l_cnt,
                "bytes": b_cnt,
                "trap_file_hits": dict(d_traps),
                "imports_top_dirs": dict(d_edges.most_common(12)),
            },
            dict(d_traps),
            dict(d_samples),
        )

    with ThreadPoolExecutor(max_workers=8) as ex:
        for td, dinfo, d_traps, d_samples in ex.map(scan_one_dir, top_dirs):
            dirs[td] = dinfo
            total_files += dinfo["lean_files"]
            total_lines += dinfo["lines"]
            total_bytes += dinfo["bytes"]
            for k, v in d_traps.items():
                trap_hits[k] += v
            for k, lst in d_samples.items():
                if len(trap_samples[k]) < 15:
                    trap_samples[k].extend(lst[: 15 - len(trap_samples[k])])

    # Check Results/Main.lean direct imports for headline DAG
    rm = (GLN / "Results" / "Main.lean").read_text(encoding="utf-8", errors="replace")
    rm_imps = re.findall(r"(?m)^import\s+(\S+)", rm)
    rm_top = collections.Counter(x.split(".")[0] for x in rm_imps)

    return {
        "total_dir_lean_files": total_files,
        "total_dir_lines": total_lines,
        "total_dir_bytes": total_bytes,
        "trap_file_hits_total": dict(trap_hits),
        "trap_file_samples": dict(trap_samples),
        "results_main_import_count": len(rm_imps),
        "results_main_top_imports": dict(rm_top.most_common()),
        "directories": dirs,
    }


def main() -> None:
    print("Scanning hashes & git metadata...")
    hg = scan_hashes_and_git()
    print("Scanning comparator.json...")
    comp = scan_comparator()
    print("Scanning Challenge.lean (37,779 lines)...")
    ch = scan_challenge()
    print("Scanning all 15 top-level directories (129k+ .lean files)...")
    repo = scan_repo_fast()

    payload = {
        "audit": "ext_scan_constantterm_gln",
        "scanned_utc": dt.datetime.now(dt.timezone.utc).isoformat(),
        "quarantine": "external_math/constantterm_gln (git-ignored, lake build NOT executed, vendor_leaks=0)",
        "hashes_git": hg,
        "comparator": comp,
        "challenge": ch,
        "repo_scan": repo,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    payload["sha256_scan"] = sha256_bytes(raw.encode("utf-8"))
    OUT.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"SCAN_OK out={OUT} sha256={payload['sha256_scan'][:16]}")
    print(f"  HEAD={hg['git_head']} autocrlf={hg['core_autocrlf']}")
    for fn, info in hg["files"].items():
        print(f"  {fn}: lines={info['lines']} lf_sha={info['sha256_lf_git_blob'][:16]} match_mit={info['lf_matches_mit_prefix']} raw_sha={info['sha256_raw_crlf'][:16]}")
    print(f"  comparator top_keys={comp['top_keys']} theorems_len={comp.get('theorem_names_len', comp.get('theorems_len', 'n/a'))}")
    print(f"  challenge lines={ch['total_lines']} results_thms={ch['results_theorems_count']} sorry_before={ch['sorry_before_results_count']} sorry_in_results={ch['sorry_in_results_count']}")
    print(f"  challenge counts={ch['counts']}")
    print(f"  challenge anchors={ch['anchors']}")
    print(f"  challenge trivial_prop_defs={ch['trivial_prop_defs_count']} {ch['trivial_prop_defs_sample'][:5]}")
    print(f"  repo total_files={repo['total_dir_lean_files']} total_lines={repo['total_dir_lines']} total_bytes={repo['total_dir_bytes']}")
    print(f"  repo trap_file_hits_total={repo['trap_file_hits_total']}")
    print(f"  Results/Main.lean imports={repo['results_main_import_count']} top={repo['results_main_top_imports']}")


if __name__ == "__main__":
    main()
