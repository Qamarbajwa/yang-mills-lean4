from __future__ import annotations

import json
import sys
from pathlib import Path

import torch

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT / "src") not in sys.path:
    sys.path.insert(0, str(ROOT / "src"))

from ymmg.su3_lattice_4d import run_probe_570_milestone_f23_rank8_spinodal_and_sd_star_4d


def main() -> int:
    if not torch.cuda.is_available():
        raise RuntimeError("Probe 570 requires an active CUDA GPU device.")

    report = run_probe_570_milestone_f23_rank8_spinodal_and_sd_star_4d(device="cuda")
    out_path = ROOT / "reports" / "probe_570_milestone_f23_rank8_spinodal_and_sd_star_gpu.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")

    weyl = report["weyl_rank8_saturation"]
    sun = report["sun_bulk_spinodal_sweep"]["groups"]
    print(
        f"[Probe 570 | Milestone F23] device={report['device']} ({report['gpu_name']}) "
        f"elapsed={report['elapsed_sec']:.2f}s PeakAlloc={report['peak_vram_allocated_mb']:.2f} MB"
    )
    print(
        f"  4D Weyl Gaps: SU(3)={weyl['SU(3)']['gap_4d']:.6f} (cov=100%), "
        f"SU(4)={weyl['SU(4)']['gap_4d']:.6f}, SU(5)={weyl['SU(5)']['gap_4d']:.6f}"
    )
    for b_key, row in report["su3_link_star_sd_balance"]["betas"].items():
        print(
            f"  SD {b_key}: <e_star>={row['e_star_mean']:.6f} >= {row['sd_floor_2_over_2_plus_3beta']:.6f} | "
            f"LHS={row['ibp_lhs_48_1_minus_e']:.4f} vs RHS={row['ibp_rhs_sum8_psi_dS']:.4f} "
            f"(rel_err={row['ibp_rel_err']:.5f})"
        )
    for g_key in ("SU(3)", "SU(4)", "SU(5)"):
        g = sun[g_key]
        print(
            f"  {g_key} b-sweep: drop={g['total_drop_across_belt']:.4f} | "
            f"max_slope={g['max_step_cliff_slope']:.3f} | hyst_area={g['hysteresis_loop_area']:.5f}"
        )
    print(f"  ALL_PASS={report['all_checks_pass']} | sha256={report['sha256']}")
    return 0 if report["all_checks_pass"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
