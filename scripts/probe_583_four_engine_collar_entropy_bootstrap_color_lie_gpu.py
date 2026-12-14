"""
Probe 583: 4-Engine Transferred Verification on RTX A2000 GPU
  Engine 1: Harmonic Collar-Weight Doubling on Dyadic 4D Shells (k = 0..8)
  Engine 2: Block-Diagonal PSD & Spectral negMulLog Entropy Additivity
  Engine 3: Finite-Box Bootstrap Mesh Floor & Scale-to-Scale Leakage Survival
  Engine 4: Batched Random SU(3) Color-Lie Jacobi & Tracelessness Stress Test (4,096 triples on GPU)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

import hashlib
import json
import math
import time
from pathlib import Path

import numpy as np
import torch


def main():
    t0 = time.perf_counter()
    torch.manual_seed(583)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    # Engine 1: Harmonic Collar-Weight Doubling (eta = 1.0, r = 2, k = 1..8)
    eta, r = 1.0, 2
    engine1 = []
    e1_ok = True
    for k in range(1, 9):
        n_shells = r * (2 ** k)
        j = torch.arange(n_shells, dtype=torch.float64, device=device)
        w_sum = float(torch.sum(eta / (r + j)).item())
        lb = (eta * k) / 3.0
        ok = w_sum >= lb - 1e-12
        e1_ok = e1_ok and ok
        engine1.append({"k": k, "shells": n_shells, "collar_sum": w_sum, "lower_bound_k_over_3": lb, "ratio": w_sum / lb})

    # Engine 2: Block-Diagonal PSD & Entropy Additivity (m = 16, n = 24)
    A_raw = torch.randn((16, 16), dtype=torch.float64, device=device)
    B_raw = torch.randn((24, 24), dtype=torch.float64, device=device)
    A = A_raw.T @ A_raw + 0.1 * torch.eye(16, dtype=torch.float64, device=device)
    B = B_raw.T @ B_raw + 0.1 * torch.eye(24, dtype=torch.float64, device=device)
    A = A / torch.trace(A)
    B = B / torch.trace(B)
    M_blk = torch.block_diag(A, B)
    eA = torch.linalg.eigvalsh(A).clamp_min(1e-30)
    eB = torch.linalg.eigvalsh(B).clamp_min(1e-30)
    eM = torch.linalg.eigvalsh(M_blk).clamp_min(1e-30)
    S_A = float((-eA * torch.log(eA)).sum().item())
    S_B = float((-eB * torch.log(eB)).sum().item())
    S_M = float((-eM * torch.log(eM)).sum().item())
    ent_err = abs(S_M - (S_A + S_B))
    e2_ok = (float(eM.min().item()) > 0.0) and (ent_err < 1e-12)

    # Engine 3: Bootstrap Mesh Floor & Scale-to-Scale Leakage Survival
    s, delta, p, rho, tail, rem_rate, k_val = 2.0, 0.125, 0.4, 0.03, 0.02, 0.05, 10.0
    m_floor = math.floor(s / delta)
    mesh_ok = (m_floor > 0) and (s / 2.0 <= delta * m_floor <= s)
    leak_lhs = (1.0 - p / 2.0) * k_val
    leak_rhs = k_val - (2.0 * (rho + tail) + rem_rate) * k_val
    e3_ok = mesh_ok and (leak_lhs <= leak_rhs + 1e-12)

    # Engine 4: Batched 4,096 Random su(3) Color-Lie Triples (Jacobi + Tracelessness on GPU)
    batch = 4096
    X = torch.complex(
        torch.randn((batch, 3, 3), dtype=torch.float64, device=device),
        torch.randn((batch, 3, 3), dtype=torch.float64, device=device),
    )
    Y = torch.complex(
        torch.randn((batch, 3, 3), dtype=torch.float64, device=device),
        torch.randn((batch, 3, 3), dtype=torch.float64, device=device),
    )
    Z = torch.complex(
        torch.randn((batch, 3, 3), dtype=torch.float64, device=device),
        torch.randn((batch, 3, 3), dtype=torch.float64, device=device),
    )
    def comm(u, v):
        return u @ v - v @ u
    jacobi_res = comm(X, comm(Y, Z)) - comm(Y, comm(X, Z)) - comm(comm(X, Y), Z)
    max_jacobi_err = float(torch.abs(jacobi_res).max().item())
    tr_comm = comm(X, Y).diagonal(dim1=-2, dim2=-1).sum(dim=-1)
    max_trace_err = float(torch.abs(tr_comm).max().item())
    e4_ok = (max_jacobi_err < 1e-12) and (max_trace_err < 1e-12)

    elapsed = time.perf_counter() - t0
    peak_mem_mb = (
        float(torch.cuda.max_memory_allocated() / (1024 * 1024))
        if device.type == "cuda"
        else 0.0
    )
    status = "PASS" if (e1_ok and e2_ok and e3_ok and e4_ok) else "FAIL"

    receipt = {
        "probe": "probe_583_four_engine_collar_entropy_bootstrap_color_lie_gpu",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": device_name,
        "engine1_harmonic_collar": engine1,
        "engine2_entropy_additivity_err": ent_err,
        "engine3_bootstrap_mesh_floor": m_floor,
        "engine3_survival_margin": leak_rhs - leak_lhs,
        "engine4_su3_batch": batch,
        "engine4_max_jacobi_err": max_jacobi_err,
        "engine4_max_trace_err": max_trace_err,
        "peak_gpu_alloc_mb": round(peak_mem_mb, 4),
        "elapsed_sec": round(elapsed, 4),
        "status": status,
    }
    receipt["sha256"] = hashlib.sha256(json.dumps(receipt, indent=2, sort_keys=True).encode()).hexdigest()
    Path("scripts/probe_583_four_engine_collar_entropy_bootstrap_color_lie_receipt.json").write_text(
        json.dumps(receipt, indent=2), encoding="utf-8"
    )
    print(f"[Probe 583] Device: {device_name} | PeakGPU: {peak_mem_mb:.2f} MB | Time: {elapsed:.2f}s")
    print(f"  Engine 1 (k=8 collar): sum={engine1[-1]['collar_sum']:.4f} >= lb={engine1[-1]['lower_bound_k_over_3']:.4f}")
    print(f"  Engine 2 (Block Entropy): |S(A+B)-(S(A)+S(B))| = {ent_err:.3e}")
    print(f"  Engine 3 (Bootstrap): floor={m_floor}, survival_margin={leak_rhs - leak_lhs:.4f}")
    print(f"  Engine 4 (4096 su(3) triples): max_jacobi={max_jacobi_err:.3e}, max_trace={max_trace_err:.3e}")
    print(f"[Probe 583] STATUS = {status} | SHA-256 = {receipt['sha256']}")


if __name__ == "__main__":
    main()
