"""
Probe 571 — Divided (5, 6) Adversarial Cartan Toron Stress Probe (CUDA Test #145).
Preserves WitnessBoundSUN3Tier2HorizonLock true false false (TIER2-FLAG2 strictly OPEN).

Verifies on NVIDIA RTX A2000 (< 3.5 GB VRAM) reusing existing SU(3) lattice helpers:
- C145-A: 4-channel divided (5, 6) identity p5+ + p5- + p6_C + p6_F == 1 (< 1e-14),
          Z_3 vortex (0.25, 0.75, 0, 0), and Weingarten's 3/4 flag law on Haar SU(3).
- C145-B: Split-court gauge-invariant commutator shear K_AB = 1 - (1/3) Re Tr(W_A W_B W_A^dag W_B^dag)
          giving E_{W_A ~ Haar}[K_AB] == p6(W_B) = 1.0 against a traceless Cartan toron.
- C145-C: Pinned x=0 commuting staggered Cartan flux wall on 12^4:
          4D Abelian U(1)^2 stays frozen at p6_F == 0, K_AB == 0 across x=0..6,
          whereas 4D SU(3) (beta in {5.70, 6.20, 6.80}) ignites Outer Buffer x=1
          (R_flag > 0.50, K_AB > 0.05) and restores Inner Core x=6 (R_flag in [0.70, 0.80]).
"""

from __future__ import annotations

import hashlib
import json
import math
import sys
import time
from pathlib import Path
from typing import Any

import torch

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT / "src") not in sys.path:
    sys.path.insert(0, str(ROOT / "src"))

from ymmg.su3_lattice_4d import (  # noqa: E402
    _f23_cabibbo_marinari_sweep_4d,
    _f23_parity_masks_4d,
    _f23_sample_haar_sun,
)


def divided_56_channels(u: torch.Tensor) -> tuple[torch.Tensor, torch.Tensor, torch.Tensor, torch.Tensor]:
    """Compute (p5_plus, p5_minus, p6_cartan, p6_flag) for batched 3x3 SU(3) matrices."""
    tr = u[..., 0, 0] + u[..., 1, 1] + u[..., 2, 2]
    p5_plus = (tr.real ** 2) / 9.0
    p5_minus = (tr.imag ** 2) / 9.0
    u00, u11, u22 = u[..., 0, 0], u[..., 1, 1], u[..., 2, 2]
    p6_cartan = ((u00 - u11).abs() ** 2 + (u11 - u22).abs() ** 2 + (u22 - u00).abs() ** 2) / 9.0
    diag_sq = u00.abs() ** 2 + u11.abs() ** 2 + u22.abs() ** 2
    tot_sq = (u.abs() ** 2).sum(dim=(-2, -1))
    p6_flag = (tot_sq - diag_sq).clamp_min(0.0) / 3.0
    return p5_plus, p5_minus, p6_cartan, p6_flag


def commutator_shear_kab(w_a: torch.Tensor, w_b: torch.Tensor) -> torch.Tensor:
    """Gauge-invariant commutator shear K_AB = 1 - (1/3) Re Tr(W_A W_B W_A^dag W_B^dag)."""
    comm = w_a @ w_b @ w_a.mH @ w_b.mH
    tr = comm[..., 0, 0] + comm[..., 1, 1] + comm[..., 2, 2]
    return 1.0 - tr.real / 3.0


def _plaquette_plane(u: torch.Tensor, mu: int, nu: int) -> torch.Tensor:
    u_mu = u[..., mu, :, :]
    u_nu = u[..., nu, :, :]
    u_nu_xpmu = torch.roll(u_nu, shifts=-1, dims=mu)
    u_mu_xpnu = torch.roll(u_mu, shifts=-1, dims=nu)
    return u_mu @ u_nu_xpmu @ u_mu_xpnu.mH @ u_nu.mH


def _build_pinned_cartan_wall_lattice(
    l_size: int, device: torch.device, dtype: torch.dtype, gen: torch.Generator
) -> tuple[torch.Tensor, torch.Tensor]:
    """Initialize 4D SU(3) lattice with x=0 hyperplane pinned to a commuting staggered Cartan flux wall."""
    u = _f23_sample_haar_sun((l_size, l_size, l_size, l_size, 4), 3, device, gen).to(dtype)
    # Staggered diagonal Cartan flux on x=0 hyperplane (mu in {1, 2, 3} and t=0):
    # U_1(x=0, y, z, t) = diag(1, w, w^2) for even y, diag(1, w^2, w) for odd y -> commuting diagonal wall
    omega = complex(-0.5, math.sqrt(3.0) / 2.0)
    omega2 = complex(-0.5, -math.sqrt(3.0) / 2.0)
    w_even = torch.diag(torch.tensor([1.0 + 0j, omega, omega2], dtype=dtype, device=device))
    w_odd = torch.diag(torch.tensor([1.0 + 0j, omega2, omega], dtype=dtype, device=device))
    eye3 = torch.eye(3, dtype=dtype, device=device)

    u[0, :, :, :, :] = eye3
    for y in range(l_size):
        mat = w_even if (y % 2 == 0) else w_odd
        u[0, y, :, :, 1] = mat
        u[0, y, :, :, 2] = w_even
        u[0, y, :, :, 3] = w_odd
    wall_slice = u[0].clone()
    return u, wall_slice


def run_probe_571_flag2_divided_56_toron_stress_4d(
    device: str = "cuda",
    seed: int = 20261213,
    l_size: int = 12,
    betas: tuple[float, ...] = (5.70, 6.20, 6.80),
    n_therm: int = 10,
    n_meas: int = 4,
) -> dict[str, Any]:
    dev = torch.device(device if (device != "cuda" or torch.cuda.is_available()) else "cpu")
    if dev.type == "cuda":
        torch.cuda.synchronize(dev)
        torch.cuda.reset_peak_memory_stats(dev)
    t0 = time.perf_counter()
    gen = torch.Generator(device=dev)
    gen.manual_seed(int(seed))

    # -------------------------------------------------------------------------
    # C145-A: Divided (5, 6) 4-channel identity, Z_3 vortex, & Weingarten 3/4 law
    # -------------------------------------------------------------------------
    u_haar = _f23_sample_haar_sun((16384,), 3, dev, gen)
    p5p, p5m, p6c, p6f = divided_56_channels(u_haar)
    sum_err = float((p5p + p5m + p6c + p6f - 1.0).abs().max().item())
    m_p5p = float(p5p.mean().item())
    m_p5m = float(p5m.mean().item())
    m_p6c = float(p6c.mean().item())
    m_p6f = float(p6f.mean().item())
    r_flag_haar = m_p6f / max(m_p6c + m_p6f, 1e-15)

    omega = complex(-0.5, math.sqrt(3.0) / 2.0)
    z3_vortex = (omega * torch.eye(3, dtype=torch.complex128, device=dev)).unsqueeze(0)
    v5p, v5m, v6c, v6f = [float(t.item()) for t in divided_56_channels(z3_vortex)]
    z3_ok = (abs(v5p - 0.25) < 1e-13) and (abs(v5m - 0.75) < 1e-13) and (v6c < 1e-13) and (v6f < 1e-13)
    weingarten_ok = (
        sum_err < 1e-14
        and z3_ok
        and abs(r_flag_haar - 0.75) < 0.015
        and abs(m_p5p - 1.0 / 18.0) < 0.01
        and abs(m_p5m - 1.0 / 18.0) < 0.01
        and abs(m_p6c - 2.0 / 9.0) < 0.015
        and abs(m_p6f - 6.0 / 9.0) < 0.015
    )

    # -------------------------------------------------------------------------
    # C145-B: Split-court gauge-invariant commutator shear K_AB vs traceless Cartan toron
    # -------------------------------------------------------------------------
    omega2 = complex(-0.5, -math.sqrt(3.0) / 2.0)
    w_toron = torch.diag(torch.tensor([1.0 + 0j, omega, omega2], dtype=torch.complex128, device=dev))
    kab_vals = commutator_shear_kab(u_haar, w_toron.unsqueeze(0).expand_as(u_haar))
    kab_mean = float(kab_vals.mean().item())
    kab_ok = abs(kab_mean - 1.0) < 0.015
    del u_haar, p5p, p5m, p6c, p6f, kab_vals

    # -------------------------------------------------------------------------
    # C145-C: Pinned x=0 commuting Cartan flux wall on 12^4: 4D U(1)^2 vs 4D SU(3)
    # -------------------------------------------------------------------------
    # 4D Abelian U(1)^2 control: diagonal Cartan matrices everywhere
    th1 = 2.0 * math.pi * torch.rand((l_size, l_size, l_size, l_size, 4), dtype=torch.float32, device=dev, generator=gen)
    th2 = 2.0 * math.pi * torch.rand((l_size, l_size, l_size, l_size, 4), dtype=torch.float32, device=dev, generator=gen)
    th3 = -(th1 + th2)
    u_u1sq = torch.zeros((l_size, l_size, l_size, l_size, 4, 3, 3), dtype=torch.complex64, device=dev)
    u_u1sq[..., 0, 0] = torch.exp(1j * th1)
    u_u1sq[..., 1, 1] = torch.exp(1j * th2)
    u_u1sq[..., 2, 2] = torch.exp(1j * th3)
    p12_u1 = _plaquette_plane(u_u1sq, 1, 2)
    p23_u1 = _plaquette_plane(u_u1sq, 2, 3)
    _, _, _, u1_p6f = divided_56_channels(p12_u1)
    u1_kab = commutator_shear_kab(p12_u1, p23_u1)
    u1_max_p6f = float(u1_p6f.abs().max().item())
    u1_max_kab = float(u1_kab.abs().max().item())
    u1_frozen_ok = (u1_max_p6f < 1e-6) and (u1_max_kab < 1e-6)
    del u_u1sq, p12_u1, p23_u1, u1_p6f, u1_kab, th1, th2, th3

    # 4D SU(3) pinned-wall stress test across betas
    masks = _f23_parity_masks_4d(l_size, dev)
    su3_rows: dict[str, Any] = {}
    su3_all_ok = True
    half_x = l_size // 2

    for beta_val in betas:
        u_lat, wall_slice = _build_pinned_cartan_wall_lattice(l_size, dev, torch.complex128, gen)
        for _ in range(n_therm):
            _f23_cabibbo_marinari_sweep_4d(u_lat, float(beta_val), masks, gen, n_overrelax=1)
            u_lat[0] = wall_slice

        rflag_by_x = [0.0] * (half_x + 1)
        kab_by_x = [0.0] * (half_x + 1)
        for _ in range(n_meas):
            _f23_cabibbo_marinari_sweep_4d(u_lat, float(beta_val), masks, gen, n_overrelax=1)
            u_lat[0] = wall_slice
            p12 = _plaquette_plane(u_lat, 1, 2)
            p23 = _plaquette_plane(u_lat, 2, 3)
            _, _, c12, f12 = divided_56_channels(p12)
            kab12 = commutator_shear_kab(p12, p23)
            for x in range(half_x + 1):
                p6c_x = float(c12[x].mean().item())
                p6f_x = float(f12[x].mean().item())
                rflag_by_x[x] += p6f_x / max(p6c_x + p6f_x, 1e-12)
                kab_by_x[x] += float(kab12[x].mean().item())
            del p12, p23, c12, f12, kab12

        rflag_by_x = [v / n_meas for v in rflag_by_x]
        kab_by_x = [v / n_meas for v in kab_by_x]
        beta_ok = (
            rflag_by_x[0] < 1e-5
            and rflag_by_x[1] > 0.50
            and kab_by_x[1] > 0.05
            and 0.70 <= rflag_by_x[half_x] <= 0.80
        )
        su3_all_ok = su3_all_ok and beta_ok
        su3_rows[f"beta_{beta_val:.2f}"] = {
            "R_flag_wall_x0": round(rflag_by_x[0], 6),
            "R_flag_buffer_x1": round(rflag_by_x[1], 6),
            "K_AB_buffer_x1": round(kab_by_x[1], 6),
            "R_flag_core_x6": round(rflag_by_x[half_x], 6),
            "K_AB_core_x6": round(kab_by_x[half_x], 6),
            "pass": beta_ok,
        }
        del u_lat, wall_slice
        if dev.type == "cuda":
            torch.cuda.empty_cache()

    elapsed = time.perf_counter() - t0
    peak_mb = float(torch.cuda.max_memory_allocated(dev) / (1024.0 ** 2)) if dev.type == "cuda" else 0.0
    checks = {
        "c145a_divided_56_and_weingarten_ok": weingarten_ok,
        "c145b_commutator_shear_toron_ok": kab_ok,
        "c145c_u1_sq_frozen_ok": u1_frozen_ok,
        "c145c_su3_buffer_ignition_and_core_restoration_ok": su3_all_ok,
        "vram_under_3500mb_ok": peak_mb < 3500.0,
    }
    payload: dict[str, Any] = {
        "probe_id": "probe_571_flag2_divided_56_toron_stress_gpu",
        "cuda_test": "test_145_flag2_divided_56_toron_stress_4d",
        "device": dev.type,
        "gpu_name": torch.cuda.get_device_name(dev) if dev.type == "cuda" else "cpu",
        "L": l_size,
        "elapsed_sec": round(elapsed, 2),
        "peak_vram_allocated_mb": round(peak_mb, 2),
        "all_checks_pass": all(checks.values()),
        "checks": checks,
        "c145a": {
            "partition_max_err": sum_err,
            "haar_means": {"p5_plus": m_p5p, "p5_minus": m_p5m, "p6_cartan": m_p6c, "p6_flag": m_p6f},
            "R_flag_haar": r_flag_haar,
            "z3_vortex": [v5p, v5m, v6c, v6f],
        },
        "c145b": {"K_AB_haar_vs_cartan_toron": kab_mean},
        "c145c_u1_sq": {"max_p6_flag": u1_max_p6f, "max_K_AB": u1_max_kab},
        "c145c_su3": su3_rows,
        "witness_bound_flag1a_closed": True,
        "flag2_uniform_L_crossover_gap_open": True,
    }
    payload["sha256"] = hashlib.sha256(json.dumps(payload, sort_keys=True).encode("utf-8")).hexdigest()
    return payload


def main() -> int:
    res = run_probe_571_flag2_divided_56_toron_stress_4d(device="cuda")
    out_path = ROOT / "reports" / "probe_571_flag2_divided_56_toron_stress_gpu.json"
    out_path.write_text(json.dumps(res, indent=2) + "\n", encoding="utf-8")
    print(
        f"PROBE_571_DONE | device={res['device']} | elapsed={res['elapsed_sec']}s "
        f"| PeakAlloc={res['peak_vram_allocated_mb']} MB | ALL_PASS={res['all_checks_pass']} "
        f"| SHA256={res['sha256'][:16]}..."
    )
    print("  checks:", res["checks"])
    for k, row in res["c145c_su3"].items():
        print(f"  SU3 {k}: {row}")
    return 0 if res["all_checks_pass"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
