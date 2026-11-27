"""Parallel PDF Recompiler for All 259 Contemporary LaTeX Papers Across All Workspaces.

Handles Windows MAX_PATH (>260 chars) seamlessly by staging long-path directories in a
short temporary folder during pdflatex compilation and copying the compiled PDF back via \\?\ paths.

Author: Qamar Munawer
Methodology Note: ai is being used as a tool
"""

from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor, as_completed
import os
import shutil
import subprocess
import tempfile
import time
from typing import List, Tuple

BASE = r"\\?\D:\Comfy UI"
NORMAL_BASE = r"D:\Comfy UI"
TARGET_DIRS = [
    "birch and swinnerton dyer",
    "hodge conjecture",
    "rheihman hypothesis",
    "ROSETTA_4WORKSPACE_FRIEND_AUDIT_PACK",
    "tubulance",
    "unit distance complexity",
    "yang mills and the mass gap",
    "yang-mills-lean4-papers",
]
SKIP_DIRS = {".git", ".lake", "node_modules", "__pycache__", "external_benchmarks"}


def collect_tex_pdf_targets() -> List[str]:
    pairs = []
    for target in TARGET_DIRS:
        rd = os.path.join(BASE, target)
        if not os.path.exists(rd):
            continue
        for r, dirs, files in os.walk(rd):
            dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
            fset = set(files)
            for fn in files:
                if fn.endswith(".tex") and (fn[:-4] + ".pdf") in fset:
                    pairs.append(os.path.join(r, fn))
    return sorted(pairs)


def compile_single_tex(ext_tex_path: str, idx: int) -> Tuple[str, bool, str]:
    rel_display = ext_tex_path[len(BASE) + 1 :]
    normal_path = os.path.join(NORMAL_BASE, rel_display)
    tex_dir_ext = os.path.dirname(ext_tex_path)
    tex_fn = os.path.basename(ext_tex_path)
    pdf_fn = tex_fn[:-4] + ".pdf"
    ext_pdf_path = os.path.join(tex_dir_ext, pdf_fn)

    use_temp_stage = len(normal_path) > 215
    stage_dir = None
    try:
        if use_temp_stage:
            stage_dir = tempfile.mkdtemp(prefix=f"agy_tex_{idx}_")
            for entry in os.scandir(tex_dir_ext):
                if entry.is_file() and not entry.name.endswith(".zip"):
                    shutil.copy2(entry.path, os.path.join(stage_dir, entry.name))
            work_dir = stage_dir
        else:
            work_dir = os.path.dirname(normal_path)

        cmd = ["pdflatex", "-interaction=nonstopmode", "-halt-on-error", tex_fn]
        for pass_num in (1, 2):
            proc = subprocess.run(
                cmd,
                cwd=work_dir,
                capture_output=True,
                text=True,
                errors="ignore",
                timeout=120,
            )
            built_pdf = os.path.join(work_dir, pdf_fn)
            if proc.returncode != 0 and not os.path.exists(built_pdf):
                tail = "\n".join(proc.stdout.splitlines()[-12:])
                return (rel_display, False, f"pass {pass_num} rc={proc.returncode}: {tail}")

        if use_temp_stage:
            built_pdf = os.path.join(stage_dir, pdf_fn)
            if not os.path.exists(built_pdf):
                return (rel_display, False, "missing staged pdf")
            shutil.copy2(built_pdf, ext_pdf_path)

        if os.path.exists(ext_pdf_path) and os.path.getsize(ext_pdf_path) > 1000:
            return (rel_display, True, "OK")
        return (rel_display, False, "pdf size <= 1000 bytes")
    except Exception as exc:
        return (rel_display, False, str(exc))
    finally:
        if stage_dir and os.path.exists(stage_dir):
            shutil.rmtree(stage_dir, ignore_errors=True)


def main() -> None:
    t0 = time.time()
    targets = collect_tex_pdf_targets()
    print(f"[START] Recompiling {len(targets)} .tex -> .pdf documents across 8 workspaces...")

    ok_count = 0
    failures = []

    # Group so no two threads run pdflatex inside the exact same directory simultaneously
    by_dir = {}
    for t in targets:
        by_dir.setdefault(os.path.dirname(t), []).append(t)

    def compile_dir_group(group_and_id):
        gid, group = group_and_id
        results = []
        for sub_idx, tp in enumerate(group):
            results.append(compile_single_tex(tp, gid * 100 + sub_idx))
        return results

    dir_groups = list(enumerate(by_dir.values()))
    with ThreadPoolExecutor(max_workers=10) as pool:
        futs = [pool.submit(compile_dir_group, dg) for dg in dir_groups]
        done_dirs = 0
        for fut in as_completed(futs):
            done_dirs += 1
            for rel_p, ok, msg in fut.result():
                if ok:
                    ok_count += 1
                else:
                    failures.append((rel_p, msg))
            if done_dirs % 25 == 0 or done_dirs == len(dir_groups):
                print(f"  Progress: {done_dirs}/{len(dir_groups)} directories ({ok_count} PDFs compiled)...")

    elapsed = round(time.time() - t0, 1)
    print(f"[FINISH] Compiled {ok_count}/{len(targets)} PDFs in {elapsed}s (failures={len(failures)}).")
    for rel_p, msg in failures[:20]:
        print(f"  [FAIL] {rel_p} -> {msg[:300]}")
    if failures:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
