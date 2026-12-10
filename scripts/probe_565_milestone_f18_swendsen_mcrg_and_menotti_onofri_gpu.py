from __future__ import annotations

import hashlib
import json
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "src"
if str(SRC) not in sys.path:
    sys.path.insert(0, str(SRC))

from ymmg.su3_lattice_4d import run_probe_565_milestone_f18_swendsen_mcrg_and_menotti_onofri_4d


def main() -> None:
    t0 = time.time()
    res = run_probe_565_milestone_f18_swendsen_mcrg_and_menotti_onofri_4d()
    elapsed = round(time.time() - t0, 2)
    out_path = ROOT / "reports" / "probe_565_milestone_f18_swendsen_mcrg_and_menotti_onofri_gpu.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    payload = {
        "probe": "Probe 565 — Milestone F18 Swendsen 1979 Two-Lattice MCRG & Menotti-Onofri Positivity",
        "elapsed_sec": elapsed,
        **res,
    }
    raw = json.dumps(payload, indent=2)
    out_path.write_text(raw, encoding="utf-8")
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:16]
    print(f"PROBE_565_DONE | device={res['device']} | elapsed={elapsed}s | PeakAlloc={res['peak_vram_allocated_mb']} MB | ALL_PASS={res['all_checks_pass']} | SHA256={sha}...")
    for r in res["su3_mcrg_rows"]:
        print(
            f"  SU3 MCRG b={r['beta_fine']:.2f} | P(k2)={r['P_fine_k2']:.4f}, b'={r['beta_prime_k1_vs_k2']:.4f} (dB={r['delta_beta_k1_vs_k2']:+.4f}) | "
            f"P(k3)={r['P_fine_k3']:.4f}, b'={r['beta_prime_k2_vs_k3']:.4f} (dB={r['delta_beta_k2_vs_k3']:+.4f}) | 2-loop={r['caswell_jones_2loop_pred']:+.4f}"
        )
    for r in res["u1_mcrg_rows"]:
        print(
            f"  U1  MCRG b={r['beta_fine']:.2f} | P(k2)={r['P_fine_k2']:.4f}, b'={r['beta_prime_k1_vs_k2']:.4f} (dB={r['delta_beta_k1_vs_k2']:+.4f}) | "
            f"P(k3)={r['P_fine_k3']:.4f}, b'={r['beta_prime_k2_vs_k3']:.4f} (dB={r['delta_beta_k2_vs_k3']:+.4f})"
        )
    assert res["all_checks_pass"], f"Probe 565 failed: {res['checks']}"


if __name__ == "__main__":
    main()
