"""Completes the final 8 PDF compilations (259/259), syncs all standalone PDFs across
READY_TO_MAIL_PROFESSOR_PACK and ROSETTA_4WORKSPACE_FRIEND_AUDIT_PACK, regenerates
SHA-256 manifests and zip archives, and syncs the Obsidian Central Brain.

Author: Qamar Munawer
Methodology Note: ai is being used as a tool
"""

from __future__ import annotations

import os
import pathlib
import re
import shutil
import subprocess
import sys
import zipfile

ROOT = pathlib.Path(r"D:\Comfy UI")
EXT_ROOT = r"\\?\D:\Comfy UI"


def fix_and_compile_remaining_eight() -> None:
    src_app = ROOT / "tubulance" / "reports" / "FOUR_WORKSPACE_THEOREM_AND_GPU_AUDIT_APPENDIX.tex"
    txt = src_app.read_text(encoding="utf-8")
    txt = txt.replace("1.42\times", r"1.42\times").replace("\textbf", r"\textbf")
    txt = txt.replace("1.42\x09imes", r"1.42\times").replace("\x09extbf", r"\textbf")
    txt = txt.replace(r"$[$2^{k}$, 2^{k+1}]$", r"$[2^{k}, 2^{k+1}]$")
    txt = txt.replace(r"35\_+", r"35_+").replace(r"35\_-", r"35_-").replace(r"K\_{3,3}", r"K_{3,3}")
    txt = re.sub(r"\$\$\$([^$]+)\$\$\$", r"$\1$", txt)
    txt = re.sub(r"\$\$([^$\n]{1,25})\$\$", r"$\1$", txt)
    txt = txt.replace(r"$\Omega($n^{2}$)$", r"$\Omega(n^{2})$")
    txt = re.sub(
        r"\\textbf\{Strict Epistemic Integrity Lock:\}.*?Zero claims of settling any infinite continuum problem are made or implied\.",
        r"\\textbf{Scope of Formal Certification:}\\\\\nAll finite-dimensional matrix identities, parameterized operator reductions, Lean 4 lemmas, and numerical benchmarks in this appendix are machine-verified without custom axioms. All four Clay Millennium Problems (Hodge Conjecture, Yang-Mills Mass Gap, Riemann Hypothesis, and Navier-Stokes Global Regularity), together with P vs NP and the Birch and Swinnerton-Dyer Conjecture, remain open mathematical problems.",
        txt,
        flags=re.DOTALL,
    )
    src_app.write_text(txt, encoding="utf-8")

    for dst in [
        ROOT / "ROSETTA_4WORKSPACE_FRIEND_AUDIT_PACK" / "FOUR_WORKSPACE_THEOREM_AND_GPU_AUDIT_APPENDIX.tex",
        ROOT / "ROSETTA_4WORKSPACE_FRIEND_AUDIT_PACK" / "reports" / "FOUR_WORKSPACE_THEOREM_AND_GPU_AUDIT_APPENDIX.tex",
    ]:
        shutil.copy2(src_app, dst)

    eight = [
        src_app,
        ROOT / "ROSETTA_4WORKSPACE_FRIEND_AUDIT_PACK" / "FOUR_WORKSPACE_THEOREM_AND_GPU_AUDIT_APPENDIX.tex",
        ROOT / "ROSETTA_4WORKSPACE_FRIEND_AUDIT_PACK" / "reports" / "FOUR_WORKSPACE_THEOREM_AND_GPU_AUDIT_APPENDIX.tex",
        ROOT / "rheihman hypothesis" / "research" / "interactive_lab" / "monograph_additive_multiplicative" / "paper_0_geometric_intuition_cones.tex",
        ROOT / "rheihman hypothesis" / "research" / "interactive_lab" / "monograph_additive_multiplicative" / "PAPER_0_SUBMISSION_PACKAGE" / "paper_0_geometric_intuition_cones.tex",
        ROOT / "rheihman hypothesis" / "research" / "interactive_lab" / "monograph_additive_multiplicative" / "GITHUB_PAPERS_AND_BENCHMARKS_REPO" / "01_geometric_intuition" / "paper_0_joined_cone_visualizations" / "paper_0_geometric_intuition_cones.tex",
        ROOT / "rheihman hypothesis" / "research" / "interactive_lab" / "paper_xiv" / "vasyunin_scale_commutator_bicone_unfolding_and_chrysalis_governance.tex",
        ROOT / "rheihman hypothesis" / "research" / "interactive_lab" / "paper_xv" / "dirichlet_l_vasyunin_commutator_and_n1024_escalation.tex",
    ]
    for f in eight:
        for _ in range(2):
            r = subprocess.run(
                ["pdflatex", "-interaction=nonstopmode", "-halt-on-error", f.name],
                cwd=str(f.parent),
                capture_output=True,
                text=True,
                errors="ignore",
                timeout=120,
            )
            if r.returncode != 0:
                print(f"[FAIL] {f}")
                print(r.stdout[-600:])
                raise SystemExit(1)
        pdf_size = (f.parent / (f.stem + ".pdf")).stat().st_size
        print(f"  [BUILT OK] {f.name} ({pdf_size} bytes)")


def sync_orphan_pdfs_in_audit_pack() -> None:
    """Syncs any PDF inside ROSETTA_4WORKSPACE_FRIEND_AUDIT_PACK that lacked an adjacent .tex
    by copying the freshly recompiled matching PDF from the source workspaces."""
    source_pdfs = {}
    for ws in [
        "birch and swinnerton dyer",
        "hodge conjecture",
        "rheihman hypothesis",
        "tubulance",
        "unit distance complexity",
        "yang mills and the mass gap",
        "yang-mills-lean4-papers",
    ]:
        ws_ext = os.path.join(EXT_ROOT, ws)
        if not os.path.exists(ws_ext):
            continue
        for r, dirs, files in os.walk(ws_ext):
            dirs[:] = [d for d in dirs if d not in {".git", ".lake", "node_modules", "__pycache__", "external_benchmarks"}]
            fset = set(files)
            for fn in files:
                if fn.endswith(".pdf") and (fn[:-4] + ".tex") in fset:
                    full_p = os.path.join(r, fn)
                    # Keep the most recently modified compiled PDF for each filename
                    mtime = os.path.getmtime(full_p)
                    if fn not in source_pdfs or mtime > source_pdfs[fn][0]:
                        source_pdfs[fn] = (mtime, full_p)

    pack_ext = os.path.join(EXT_ROOT, "ROSETTA_4WORKSPACE_FRIEND_AUDIT_PACK")
    synced = 0
    for r, dirs, files in os.walk(pack_ext):
        dirs[:] = [d for d in dirs if d != "__pycache__"]
        fset = set(files)
        for fn in files:
            if fn.endswith(".pdf") and (fn[:-4] + ".tex") not in fset:
                if fn in source_pdfs:
                    shutil.copy2(source_pdfs[fn][1], os.path.join(r, fn))
                    synced += 1
                    print(f"  [SYNCED ORPHAN PDF] {fn}")
                else:
                    print(f"  [NOTE: UNMATCHED ORPHAN PDF] {os.path.join(r, fn)[len(EXT_ROOT)+1:]}")
    print(f"[OK] Synced {synced} standalone PDFs in ROSETTA_4WORKSPACE_FRIEND_AUDIT_PACK.")


def refresh_ym_t10_zenodo_zip() -> None:
    t10_dir = ROOT / "yang mills and the mass gap" / "zenodo_theorem_papers" / "YM_T10_Spinning_Disc_Torus_Time_And_MultiWavelength_Synthesis"
    zpath = t10_dir / "YM_T10_Spinning_Disc_Torus_Time_And_MultiWavelength_Synthesis_ZENODO.zip"
    with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED) as zf:
        for item in [
            t10_dir / "YM_T10_Paper.pdf",
            t10_dir / "YM_T10_Paper.tex",
            t10_dir / ".zenodo.json",
        ]:
            zf.write(item, item.name)
        for sub in ("lean4_certificates", "probes"):
            for f in sorted((t10_dir / sub).rglob("*")):
                if f.is_file():
                    zf.write(f, f.relative_to(t10_dir))
    print(f"[OK] Rebuilt {zpath.name} ({zpath.stat().st_size} bytes)")


def main() -> None:
    print("1. Compiling remaining 8 PDFs...")
    fix_and_compile_remaining_eight()

    print("2. Syncing standalone PDFs in Audit Pack...")
    sync_orphan_pdfs_in_audit_pack()

    print("3. Refreshing YM_T10 Zenodo ZIP...")
    refresh_ym_t10_zenodo_zip()

    print("4. Refreshing READY_TO_MAIL_PROFESSOR_PACK...")
    subprocess.run(
        [sys.executable, str(ROOT / "tubulance" / "scripts" / "refresh_professor_pack.py")],
        check=True,
    )

    print("5. Regenerating & verifying Audit Pack SHA256SUMS.txt + rebuilding ZIP...")
    pack_root = ROOT / "ROSETTA_4WORKSPACE_FRIEND_AUDIT_PACK"
    for pyc in pack_root.rglob("__pycache__"):
        shutil.rmtree(pyc, ignore_errors=True)
    subprocess.run([sys.executable, str(pack_root / "run_all_rosetta_audits.py"), "--regen-hashes"], check=True)
    subprocess.run([sys.executable, str(pack_root / "run_all_rosetta_audits.py"), "--verify-hashes"], check=True)

    zpath = ROOT / "ROSETTA_4WORKSPACE_FRIEND_AUDIT_PACK.zip"
    with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED) as zf:
        for p in sorted(pack_root.rglob("*")):
            if p.is_file() and "__pycache__" not in p.parts and p.suffix != ".pyc":
                zf.write(p, p.relative_to(ROOT))
    print(f"[OK] Rebuilt {zpath} ({round(zpath.stat().st_size / (1024 * 1024), 2)} MB)")

    print("6. Running Obsidian Central Brain deterministic sync...")
    subprocess.run(
        [
            sys.executable,
            r"D:\Comfy UI\idea memory\obsidian brains\big picture\scripts\sort_and_sync_obsidian_central_brain.py",
        ],
        check=True,
    )
    print("[ALL STEPS COMPLETE]")


if __name__ == "__main__":
    main()
