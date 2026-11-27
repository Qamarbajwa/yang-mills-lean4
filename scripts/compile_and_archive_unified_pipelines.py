"""
Compiles all 5 newly created unified pipeline monographs (P2..P6) twice with pdflatex,
verifies 0 forbidden metadata matches (Rosetta/university/city/email),
safely archives strictly unpublished micro-paper folders (skipping any folder containing
a real Zenodo DOI in .tex or .zenodo.json), and prints a complete verification table.
"""

from __future__ import annotations
import json
import re
import shutil
import subprocess
from pathlib import Path


def win_long(p: Path) -> Path:
    s = str(p.resolve())
    if not s.startswith("\\\\?\\"):
        return Path("\\\\?\\" + s)
    return p


TARGETS = [
    ("P1_YANG_MILLS_4D", Path(r"D:\Comfy UI\yang mills and the mass gap\paper\YANG_MILLS_UNIFIED_PIPELINE_MONOGRAPH.tex")),
    ("P2_HODGE_CONJECTURE", Path(r"D:\Comfy UI\hodge conjecture\paper\HODGE_UNIFIED_CHIRAL_SPIN8_SYZYGY_AND_MODULI_PIPELINE.tex")),
    ("P3_RIEMANN_HYPOTHESIS", Path(r"D:\Comfy UI\rheihman hypothesis\paper\RIEMANN_UNIFIED_EXTERIOR_WEDGE_DISPERSION_AND_WEIL_PIPELINE.tex")),
    ("P4_NAVIER_STOKES_AND_COMPUTE", Path(r"D:\Comfy UI\tubulance\paper\NAVIER_STOKES_PFAFFIAN_AND_SILICON_SCHUR_UNIFIED_PIPELINE.tex")),
    ("P5_BIRCH_SWINNERTON_DYER", Path(r"D:\Comfy UI\birch and swinnerton dyer\paper\BSD_UNIFIED_MODULAR_SELMER_AND_CASSELS_TATE_PIPELINE.tex")),
    ("P6_UNIT_DISTANCE_AND_RELATIONAL_CHIP_GEOMETRY", Path(r"D:\Comfy UI\unit distance complexity\paper\UDC_UNIFIED_RELATIONAL_CLOCK_RIGIDITY_AND_CHIP_PIPELINE.tex")),
]

FORBIDDEN_RE = re.compile(r"Rosetta|rosetta|Brandenburg|Cottbus|@b-tu", re.IGNORECASE)
BACKTICK_RE = re.compile(r"`([^`\n]+)`")


def sanitize_tex_backticks(txt: str) -> str:
    def _repl(m: re.Match[str]) -> str:
        inner = m.group(1).replace("\\_", "_").replace("_", "\\_").replace("\\%", "%").replace("%", "\\%")
        return f"\\texttt{{{inner}}}"
    txt = BACKTICK_RE.sub(_repl, txt)
    txt = re.sub(r"\*\*([^\*\n]+)\*\*", r"\\textbf{\1}", txt)
    return txt


def compile_and_check() -> None:
    print("=== 1. SANITIZING, COMPILING & AUDITING ALL 6 UNIFIED MONOGRAPHS ===")
    for pid, tex_path in TARGETS:
        orig = tex_path.read_text(encoding="utf-8")
        txt = sanitize_tex_backticks(orig)
        if txt != orig:
            tex_path.write_text(txt, encoding="utf-8")
        hits = FORBIDDEN_RE.findall(txt)
        assert not hits, f"{pid} has forbidden tokens: {hits}"
        assert "\\author{Qamar Munawer}" in txt, f"{pid} missing author lock"
        assert "ai is being used as a tool" in txt, f"{pid} missing AI disclosure"
        assert "\\begin{theorem}" not in txt, f"{pid} contains isolated theorem box"

        work_dir = tex_path.parent
        for pass_num in (1, 2):
            res = subprocess.run(
                ["pdflatex", "-interaction=nonstopmode", "-halt-on-error", tex_path.name],
                cwd=str(work_dir),
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
            )
            assert res.returncode == 0, f"{pid} pdflatex pass {pass_num} failed:\n{res.stdout[-1500:]}\n{res.stderr[-500:]}"

        pdf_path = tex_path.with_suffix(".pdf")
        assert pdf_path.exists() and pdf_path.stat().st_size > 20_000, f"{pid} PDF missing/too small"
        pages = "?"
        log_text = tex_path.with_suffix(".log").read_text(encoding="utf-8", errors="ignore")
        m = re.search(r"Output written on .*?\((\d+)\s+pages?", log_text, re.DOTALL)
        if m:
            pages = m.group(1)
        print(f"  [PASS] {pid}: {pdf_path.name} ({pages} pages, {pdf_path.stat().st_size:,} bytes, 0 forbidden tokens)")


def folder_has_live_doi(folder: Path) -> bool:
    for item in win_long(folder).rglob("*"):
        if item.is_file() and item.suffix in (".tex", ".json"):
            try:
                content = item.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue
            if "10.5281/zenodo." in content and "PENDING" not in content.upper():
                # Exclude collection DOIs like 24329779/24381741/24398285 if merely cited inside bibliography/intro?
                # Safer rule: if folder contains its OWN Zenodo doi in .zenodo.json or \thanks{Published on Zenodo, keep locked!
                if item.name == ".zenodo.json" or "Published on Zenodo" in content or "\\thanks{" in content:
                    return True
    return False


def archive_unpublished_microfolders() -> None:
    print("\n=== 2. ARCHIVING STRICTLY UNPUBLISHED MICRO-PAPER FOLDERS ===")
    ws_rules = [
        # (workspace_root, list_of_parent_containers_with_micro_folders, allowed_prefixes_or_names)
        (
            Path(r"D:\Comfy UI\hodge conjecture"),
            [
                Path(r"D:\Comfy UI\hodge conjecture\zenodo_standalone_papers"),
                Path(r"D:\Comfy UI\hodge conjecture\zenodo_theorem_papers"),
            ],
            tuple(["HODGE_Z"] + [f"HODGE_T{i}" for i in range(14, 28)]),
        ),
        (
            Path(r"D:\Comfy UI\rheihman hypothesis"),
            [
                Path(r"D:\Comfy UI\rheihman hypothesis\research\interactive_lab\monograph_additive_multiplicative\zenodo_standalone_papers"),
                Path(r"D:\Comfy UI\rheihman hypothesis\research\interactive_lab\monograph_additive_multiplicative\zenodo_theorem_papers"),
            ],
            ("RH_Z", "RH_T", "RH_00"),
        ),
        (
            Path(r"D:\Comfy UI\tubulance"),
            [
                Path(r"D:\Comfy UI\tubulance\zenodo_theorem_papers"),
            ],
            ("NS_00", "NS_T0", "ROSETTA_00", "ROSETTA_T06", "ROSETTA_T07", "ROSETTA_T08", "ROSETTA_T09", "ROSETTA_T10", "ROSETTA_T11", "ROSETTA_T12"),
        ),
        (
            Path(r"D:\Comfy UI\unit distance complexity"),
            [
                Path(r"D:\Comfy UI\unit distance complexity\reports"),
            ],
            ("unpublished_draft_papers_v139",),
        ),
    ]

    for ws_root, containers, prefixes in ws_rules:
        arch_root = ws_root / "zenodo_unpublished_archive_consolidated_into_pipeline"
        arch_root.mkdir(parents=True, exist_ok=True)
        moved = 0
        kept_doi = 0
        for container in containers:
            if not container.exists():
                continue
            for sub in sorted(container.iterdir()):
                if not sub.is_dir():
                    continue
                if not any(sub.name.startswith(pref) for pref in prefixes):
                    continue
                if folder_has_live_doi(sub):
                    kept_doi += 1
                    print(f"  [KEEP DOI] {sub}")
                    continue
                dst = arch_root / sub.name
                if dst.exists():
                    continue
                shutil.move(str(win_long(sub)), str(win_long(dst)))
                moved += 1
        print(f"  [{ws_root.name}] moved={moved} unpublished micro-folders -> {arch_root.name}/ | kept_doi={kept_doi}")


if __name__ == "__main__":
    compile_and_check()
    archive_unpublished_microfolders()
