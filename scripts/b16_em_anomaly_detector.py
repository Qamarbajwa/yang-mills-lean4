"""
F154 Integer B16 6-Channel EM Field, Null-Wave, Poynting Flux,
and Chirality Anomaly Detector (PyTorch + CUDA-Safe Exact int64 Kernel).

Directly backed by the Lean 4 Milestone F154 integer matrices:
  - B16  (16 x 6, entries in {-1, 0, +1}): B16^T B16 = 8 I_6 (kappa = 1.000)
  - S_t  (16 x 16 signed-perm involution): S_t B16 = B16 R_t, phi^T S_t phi = 8 (B^2 - E^2)
  - S_x  (16 x 16 signed-perm involution): S_x B16 = B16 R_x
  - W_E  (16 x 16, entries in {-2, 0, +2}): W_E = B16 star_E B16^T, phi^T W_E phi = -128 (E . B)

2-form coordinate convention: F = (-Ex, -Ey, -Ez, Bz, -By, Bx).
Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import hashlib
import json
import math
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Dict, Tuple

import torch
import torch.nn as nn


# ==============================================================================
# 1. EXACT F154 INTEGER MATRICES (Bit-for-Bit Match to Milestone F154 Lean 4)
# ==============================================================================
B16_LIST = [
    [1, -1,  0, -1,  0,  0],
    [1,  1,  0,  1,  0,  0],
    [1,  0, -1,  0, -1,  0],
    [1,  0,  1,  0,  1,  0],
    [1,  1,  0, -1,  0,  0],
    [1, -1,  0,  1,  0,  0],
    [1,  0,  1,  0, -1,  0],
    [1,  0, -1,  0,  1,  0],
    [0,  1, -1,  0,  0, -1],
    [0,  1,  1,  0,  0,  1],
    [0,  1,  1,  0,  0, -1],
    [0,  1, -1,  0,  0,  1],
    [0,  0,  0,  1, -1, -1],
    [0,  0,  0,  1,  1,  1],
    [0,  0,  0,  1,  1, -1],
    [0,  0,  0,  1, -1,  1],
]

STAR_E_LIST = [
    [0,  0, 0, 0,  0, 1],
    [0,  0, 0, 0, -1, 0],
    [0,  0, 0, 1,  0, 0],
    [0,  0, 1, 0,  0, 0],
    [0, -1, 0, 0,  0, 0],
    [1,  0, 0, 0,  0, 0],
]

PERM_T = [5, 4, 7, 6, 1, 0, 3, 2, 11, 10, 9, 8, 12, 13, 14, 15]
SGN_T  = [-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1, 1, 1, 1]

PERM_X = [4, 5, 6, 7, 0, 1, 2, 3, 8, 9, 10, 11, 15, 14, 13, 12]
SGN_X  = [-1, -1, -1, -1, -1, -1, -1, -1, 1, 1, 1, 1, -1, -1, -1, -1]


def _int_mm(x: torch.Tensor, M: torch.Tensor) -> torch.Tensor:
    """CUDA-safe exact int64 matrix multiply x @ M (avoids unsupported cuBLAS Long GEMM)."""
    return (x.unsqueeze(-1) * M).sum(dim=-2)


def build_f154_integer_tensors(device: torch.device | str = "cpu") -> Dict[str, torch.Tensor]:
    """Constructs and self-verifies the exact F154 int64 matrices on CPU, then moves to device."""
    B16 = torch.tensor(B16_LIST, dtype=torch.int64)
    star_E = torch.tensor(STAR_E_LIST, dtype=torch.int64)
    R_t = torch.diag(torch.tensor([-1, -1, -1, 1, 1, 1], dtype=torch.int64))
    R_x = torch.diag(torch.tensor([-1,  1,  1, -1, -1, 1], dtype=torch.int64))
    star_L = star_E @ R_t

    S_t = torch.zeros((16, 16), dtype=torch.int64)
    S_x = torch.zeros((16, 16), dtype=torch.int64)
    for i in range(16):
        S_t[i, PERM_T[i]] = SGN_T[i]
        S_x[i, PERM_X[i]] = SGN_X[i]

    W_E = B16 @ star_E @ B16.T                        # entries in {-2, 0, +2}
    W_sgn = torch.div(W_E, 2, rounding_mode="trunc")  # entries in {-1, 0, +1}

    # Exact F154 algebraic assertions (zero tolerance, pure int64)
    I6 = torch.eye(6, dtype=torch.int64)
    I16 = torch.eye(16, dtype=torch.int64)
    assert torch.equal(B16.T @ B16, 8 * I6)
    assert torch.equal(star_E @ star_E, I6)
    assert torch.equal(star_L @ star_L, -I6)
    assert torch.equal(R_t @ star_E, -(star_E @ R_t))
    assert torch.equal(R_x @ star_E, -(star_E @ R_x))
    assert torch.equal(S_t @ B16, B16 @ R_t)
    assert torch.equal(S_x @ B16, B16 @ R_x)
    assert torch.equal(S_t, S_t.T) and torch.equal(S_t @ S_t, I16)
    assert torch.equal(S_x, S_x.T) and torch.equal(S_x @ S_x, I16)
    assert torch.equal(S_t @ W_E @ S_t.T, -W_E)
    assert torch.equal(S_x @ W_E @ S_x.T, -W_E)

    # Extract exact 48 unordered isoclinic pairs (a < b, sgn in {-1, +1})
    tri_a, tri_b, tri_s = [], [], []
    for a in range(16):
        for b in range(a + 1, 16):
            s = int(W_sgn[a, b].item())
            if s != 0:
                tri_a.append(a)
                tri_b.append(b)
                tri_s.append(s)
    assert len(tri_a) == 48

    raw = {
        "B16": B16,
        "star_E": star_E,
        "star_L": star_L,
        "R_t": R_t,
        "R_x": R_x,
        "S_t": S_t,
        "S_x": S_x,
        "W_E": W_E,
        "W_sgn": W_sgn,
        "perm_t": torch.tensor(PERM_T, dtype=torch.long),
        "sgn_t": torch.tensor(SGN_T, dtype=torch.int64),
        "perm_x": torch.tensor(PERM_X, dtype=torch.long),
        "sgn_x": torch.tensor(SGN_X, dtype=torch.int64),
        "iso48_a": torch.tensor(tri_a, dtype=torch.long),
        "iso48_b": torch.tensor(tri_b, dtype=torch.long),
        "iso48_s": torch.tensor(tri_s, dtype=torch.int64),
    }
    return {k: v.to(device) for k, v in raw.items()}


def eb_to_f6(E: torch.Tensor, B: torch.Tensor) -> torch.Tensor:
    """Packs (E, B) [..., 3] -> F = (-Ex, -Ey, -Ez, Bz, -By, Bx) [..., 6]."""
    return torch.stack([-E[..., 0], -E[..., 1], -E[..., 2], B[..., 2], -B[..., 1], B[..., 0]], dim=-1)


def f6_to_eb(F: torch.Tensor) -> Tuple[torch.Tensor, torch.Tensor]:
    """Unpacks F = (-Ex, -Ey, -Ez, Bz, -By, Bx) [..., 6] -> (E, B) [..., 3]."""
    E = torch.stack([-F[..., 0], -F[..., 1], -F[..., 2]], dim=-1)
    B = torch.stack([F[..., 5], -F[..., 4], F[..., 3]], dim=-1)
    return E, B


# ==============================================================================
# 2. PYTORCH MODULE: ZERO-INVERSION B16 EM & ANOMALY DETECTOR
# ==============================================================================
@dataclass
class DetectorThresholds:
    subspace_fault: float = 1e-3   # ||phi_perp|| / ||phi|| threshold for hardware/channel fault
    null_mismatch: float = 0.05    # |B^2 - E^2| / (E^2 + B^2) threshold for standing-wave / near-field
    chirality: float = 0.05        # 2|E . B| / (E^2 + B^2) threshold for chiral / E.B != 0 fields


class B16EMAnomalyDetector(nn.Module):
    """
    Zero-inversion 16-channel D4 tight-frame EM sensor fusion and anomaly detector.
    Accepts batched phi [..., 16] in float32, float64, or quantized int64 on CPU/CUDA.
    """

    def __init__(self, thresholds: DetectorThresholds | None = None):
        super().__init__()
        self.thresholds = thresholds or DetectorThresholds()
        mats = build_f154_integer_tensors("cpu")
        for name, t in mats.items():
            self.register_buffer(name, t)
        self.register_buffer("B16_f", mats["B16"].to(torch.float64))
        self.register_buffer("S_t_f", mats["S_t"].to(torch.float64))
        self.register_buffer("W_E_f", mats["W_E"].to(torch.float64))
        self.register_buffer("iso48_s_f", mats["iso48_s"].to(torch.float64))

    def encode_eb(self, E: torch.Tensor, B: torch.Tensor) -> torch.Tensor:
        """Synthesizes clean 16-channel readings phi = B16 @ F (CPU & CUDA safe)."""
        F = eb_to_f6(E, B)
        if F.dtype in (torch.int32, torch.int64):
            return _int_mm(F.to(torch.int64), self.B16.T)
        B_cast = self.B16_f.to(dtype=F.dtype, device=F.device)
        return F @ B_cast.T

    def apply_St(self, phi: torch.Tensor) -> torch.Tensor:
        """O(16) exact signed-permutation action of S_t (time reflection)."""
        sgn = self.sgn_t if phi.dtype in (torch.int32, torch.int64) else self.sgn_t.to(phi.dtype)
        return sgn * phi[..., self.perm_t]

    def apply_Sx(self, phi: torch.Tensor) -> torch.Tensor:
        """O(16) exact signed-permutation action of S_x (spatial x-mirror)."""
        sgn = self.sgn_x if phi.dtype in (torch.int32, torch.int64) else self.sgn_x.to(phi.dtype)
        return sgn * phi[..., self.perm_x]

    @torch.no_grad()
    def forward_exact_int64(self, phi_int: torch.Tensor) -> Dict[str, torch.Tensor]:
        """
        Pure-integer (zero floating-point) hardware-friendly forward path (CPU & CUDA safe).
        Exact scaled outputs (exact on the 6D Maxwell subspace where r_x8 == 0):
          - F_x8        = 8 * F_hat          = B16^T phi
          - r_x8        = 8 * phi - B16 F_x8 (zero iff phi lies strictly in the 6D subspace)
          - U_x8        = 8 * (E^2 + B^2)    = phi^T phi
          - L_max_x8    = 8 * (B^2 - E^2)    = phi^T S_t phi
          - EB_x32      = 32 * (E . B)       = -sum_{48} sgn(a,b) * phi_a * phi_b
          - bog_margin  = 2 * U_x8 - |sum_48| >= 0 (F153 integer Bogomol'nyi bound)
        """
        phi = phi_int.to(torch.int64)
        F_x8 = _int_mm(phi, self.B16)
        phi_proj_x8 = _int_mm(F_x8, self.B16.T)
        r_x8 = 8 * phi - phi_proj_x8

        U_x8 = (phi * phi).sum(dim=-1)
        L_max_x8 = (phi * self.apply_St(phi)).sum(dim=-1)
        iso48_sum = (self.iso48_s * phi[..., self.iso48_a] * phi[..., self.iso48_b]).sum(dim=-1)
        EB_x32 = -iso48_sum
        bog_margin = 2 * U_x8 - iso48_sum.abs()

        return {
            "F_x8": F_x8,
            "r_x8": r_x8,
            "subspace_err_sq_x64": (r_x8 * r_x8).sum(dim=-1),
            "U_x8": U_x8,
            "L_max_x8": L_max_x8,
            "EB_x32": EB_x32,
            "bog_margin_x16": bog_margin,
        }

    def forward(self, phi: torch.Tensor) -> Dict[str, torch.Tensor]:
        """Batched differentiable PyTorch forward pass returning fields, invariants, and anomaly flags."""
        work_dtype = torch.float64 if phi.dtype in (torch.float64, torch.int64, torch.int32) else torch.float32
        x = phi.to(dtype=work_dtype)
        B = self.B16_f.to(dtype=work_dtype, device=x.device)
        s48 = self.iso48_s_f.to(dtype=work_dtype, device=x.device)

        # 1. Zero-inversion 6D field reconstruction: F_hat = (1/8) B16^T phi
        F_hat = 0.125 * (x @ B)
        E_hat, B_hat = f6_to_eb(F_hat)

        # 2. Orthogonal projection & 10D redundant subspace residual (sensor fault detector)
        phi_proj = F_hat @ B.T
        residual = x - phi_proj
        fault_ratio = torch.linalg.norm(residual, dim=-1) / torch.linalg.norm(x, dim=-1).clamp_min(1e-12)

        # 3. Exact F154 invariants on the denoised 6D projection phi_proj
        energy = 0.125 * (phi_proj * phi_proj).sum(dim=-1)                        # E^2 + B^2
        maxwell_L = 0.125 * (phi_proj * self.apply_St(phi_proj)).sum(dim=-1)      # B^2 - E^2
        iso48 = (s48 * phi_proj[..., self.iso48_a] * phi_proj[..., self.iso48_b]).sum(dim=-1)
        chirality = -0.03125 * iso48                                              # E . B

        # 4. Poynting flux vector S = E x B and invariant magnitude check
        poynting_vec = torch.cross(E_hat, B_hat, dim=-1)
        poynting_mag = torch.sqrt(
            (0.25 * (energy * energy - maxwell_L * maxwell_L) - chirality * chirality).clamp_min(0.0)
        )

        # 5. Dimensionless anomaly scores in [0, 1]
        denom = energy.clamp_min(1e-12)
        null_score = maxwell_L.abs() / denom
        chiral_score = (2.0 * chirality.abs()) / denom
        rad_efficiency = (2.0 * poynting_mag) / denom

        # 6. Anomaly flags
        is_sensor_fault = fault_ratio > self.thresholds.subspace_fault
        is_standing_wave = null_score > self.thresholds.null_mismatch
        is_chiral_anomaly = chiral_score > self.thresholds.chirality
        is_pure_plane_wave = (~is_sensor_fault) & (~is_standing_wave) & (~is_chiral_anomaly) & (energy > 1e-12)

        return {
            "F_hat": F_hat,
            "E_hat": E_hat,
            "B_hat": B_hat,
            "energy": energy,
            "maxwell_L": maxwell_L,
            "chirality": chirality,
            "poynting_vec": poynting_vec,
            "poynting_mag": poynting_mag,
            "fault_ratio": fault_ratio,
            "null_score": null_score,
            "chiral_score": chiral_score,
            "rad_efficiency": rad_efficiency,
            "is_sensor_fault": is_sensor_fault,
            "is_standing_wave": is_standing_wave,
            "is_chiral_anomaly": is_chiral_anomaly,
            "is_pure_plane_wave": is_pure_plane_wave,
        }


# ==============================================================================
# 3. UNIT TEST SUITE + SIGNED JSON REPORT
# ==============================================================================
def run_unit_tests(device: torch.device | str = "cpu") -> dict:
    print(f"Running F154 B16 EM Anomaly Detector unit tests on device={device} ...\n")
    det = B16EMAnomalyDetector().to(device)

    # Test 1: Pure Propagating Plane Waves (Circularly Polarized, Oblique k)
    k_hat = torch.tensor([1.0, 2.0, 2.0], dtype=torch.float64, device=device) / 3.0
    e1 = torch.tensor([2.0, -1.0, 0.0], dtype=torch.float64, device=device) / math.sqrt(5.0)
    e2 = torch.cross(k_hat, e1, dim=0)
    t_grid = torch.linspace(0.0, 2.0 * math.pi, 64, dtype=torch.float64, device=device)

    E_pw = torch.cos(t_grid)[:, None] * e1[None, :] + torch.sin(t_grid)[:, None] * e2[None, :]
    B_pw = torch.cross(k_hat[None, :].expand_as(E_pw), E_pw, dim=-1)
    out_pw = det(det.encode_eb(E_pw, B_pw))

    assert torch.allclose(out_pw["E_hat"], E_pw, atol=1e-13)
    assert torch.allclose(out_pw["B_hat"], B_pw, atol=1e-13)
    assert out_pw["fault_ratio"].max().item() < 1e-14
    assert out_pw["null_score"].max().item() < 1e-14
    assert out_pw["chiral_score"].max().item() < 1e-14
    assert torch.allclose(out_pw["poynting_mag"], torch.linalg.norm(out_pw["poynting_vec"], dim=-1), atol=1e-13)
    assert torch.allclose(out_pw["rad_efficiency"], torch.ones_like(t_grid), atol=1e-14)
    assert torch.allclose(out_pw["poynting_vec"] / out_pw["poynting_mag"][:, None], k_hat.expand_as(E_pw), atol=1e-13)
    assert bool(out_pw["is_pure_plane_wave"].all().item())
    print("[PASS] Test 1: Pure Plane Wave (64 circular-pol oblique phases) -> null=0, chiral=0, rad_eff=1.0000")

    # Test 2: Standing Waves (pure E node, pure B antinode, mixed)
    E_sw = torch.tensor([[2.0, 0.0, 0.0], [0.0, 0.0, 0.0], [math.sqrt(3.0), 0.0, 0.0]], dtype=torch.float64, device=device)
    B_sw = torch.tensor([[0.0, 0.0, 0.0], [0.0, 2.0, 0.0], [0.0, 1.0, 0.0]], dtype=torch.float64, device=device)
    out_sw = det(det.encode_eb(E_sw, B_sw))

    assert torch.allclose(out_sw["maxwell_L"], torch.tensor([-4.0, 4.0, -2.0], dtype=torch.float64, device=device), atol=1e-13)
    assert torch.allclose(out_sw["null_score"], torch.tensor([1.0, 1.0, 0.5], dtype=torch.float64, device=device), atol=1e-13)
    assert out_sw["chiral_score"].max().item() < 1e-14
    assert bool(out_sw["is_standing_wave"].all().item()) and bool((~out_sw["is_chiral_anomaly"]).all().item())
    print(f"[PASS] Test 2: Standing Waves (pure-E, pure-B, mixed) -> L_max={out_sw['maxwell_L'].round(decimals=4).tolist()}")

    # Test 3: Chiral Fields (E=+B, E=-B, 60-deg oblique) + Full W_E Matrix Equivalence
    E_ch = torch.tensor([[1.0, -2.0, 2.0], [1.0, -2.0, 2.0], [3.0, 0.0, 0.0]], dtype=torch.float64, device=device)
    B_ch = torch.tensor([[1.0, -2.0, 2.0], [-1.0, 2.0, -2.0], [1.5, 1.5 * math.sqrt(3.0), 0.0]], dtype=torch.float64, device=device)
    phi_ch = det.encode_eb(E_ch, B_ch)
    out_ch = det(phi_ch)

    eb_from_WE = -((phi_ch @ det.W_E_f.to(device)) * phi_ch).sum(dim=-1) / 128.0
    assert torch.allclose(out_ch["chirality"], eb_from_WE, atol=1e-13)
    assert torch.allclose(out_ch["chirality"], torch.tensor([9.0, -9.0, 4.5], dtype=torch.float64, device=device), atol=1e-13)
    assert torch.allclose(out_ch["chiral_score"], torch.tensor([1.0, 1.0, 0.5], dtype=torch.float64, device=device), atol=1e-13)
    assert out_ch["maxwell_L"].abs().max().item() < 1e-13
    assert out_ch["poynting_mag"][:2].max().item() < 1e-13
    assert torch.allclose(out_ch["poynting_mag"][2], torch.tensor(4.5 * math.sqrt(3.0), dtype=torch.float64, device=device), atol=1e-13)
    assert bool(out_ch["is_chiral_anomaly"].all().item()) and bool((~out_ch["is_standing_wave"]).all().item())
    print(f"[PASS] Test 3: Chiral Fields (E=+B, E=-B, 60 deg) -> E.B={out_ch['chirality'].round(decimals=4).tolist()}, |S|={out_ch['poynting_mag'].round(decimals=4).tolist()}")

    # Test 4: Exact F154 Reflection Parity Flip (S_t and S_x)
    out_t = det(det.apply_St(phi_ch))
    out_x = det(det.apply_Sx(phi_ch))
    assert torch.allclose(out_t["chirality"], -out_ch["chirality"], atol=1e-13)
    assert torch.allclose(out_x["chirality"], -out_ch["chirality"], atol=1e-13)
    assert torch.allclose(out_t["maxwell_L"], out_ch["maxwell_L"], atol=1e-13)
    assert torch.allclose(out_x["energy"], out_ch["energy"], atol=1e-13)
    print("[PASS] Test 4: Exact F154 Parity Flip -> S_t and S_x flip E.B -> -E.B while preserving U and B^2 - E^2")

    # Test 5: 10D Redundant Subspace Sensor-Fault Detection
    phi_bad = det.encode_eb(E_pw[:4], B_pw[:4]).clone()
    phi_bad[:, 7] += 0.35
    out_bad = det(phi_bad)
    assert bool(out_bad["is_sensor_fault"].all().item()) and bool((~out_bad["is_pure_plane_wave"]).all().item())
    fault_r = float(out_bad["fault_ratio"][0].item())
    print(f"[PASS] Test 5: Single-Channel Sensor Fault -> fault_ratio={fault_r:.4f} (flagged cleanly)")

    # Test 6: CUDA-Safe Pure int64 Exact Kernel + Bogomol'nyi Saturation
    E_int = torch.tensor([[3, -4, 0], [5, 0, 0], [2, -1, 2]], dtype=torch.int64, device=device)
    B_int = torch.tensor([[0,  0, 5], [0, 0, 0], [2, -1, 2]], dtype=torch.int64, device=device)
    res_int = det.forward_exact_int64(det.encode_eb(E_int, B_int))
    assert torch.equal(res_int["subspace_err_sq_x64"], torch.zeros(3, dtype=torch.int64, device=device))
    assert torch.equal(res_int["U_x8"], torch.tensor([400, 200, 144], dtype=torch.int64, device=device))
    assert torch.equal(res_int["L_max_x8"], torch.tensor([0, -200, 0], dtype=torch.int64, device=device))
    assert torch.equal(res_int["EB_x32"], torch.tensor([0, 0, 288], dtype=torch.int64, device=device))
    assert torch.equal(res_int["bog_margin_x16"], torch.tensor([800, 400, 0], dtype=torch.int64, device=device))
    print(f"[PASS] Test 6: Pure int64 Kernel -> U_x8={res_int['U_x8'].tolist()}, L_max_x8={res_int['L_max_x8'].tolist()}, EB_x32={res_int['EB_x32'].tolist()}, bog_margin={res_int['bog_margin_x16'].tolist()}")

    print("\nALL 6 UNIT TESTS PASSED (0 errors).")
    return {
        "module": "scripts/b16_em_anomaly_detector.py",
        "device": str(device),
        "device_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() and str(device).startswith("cuda") else "cpu",
        "utc": datetime.now(timezone.utc).isoformat(),
        "rng_calls": 0,
        "tests_passed": 6,
        "max_pw_fault_ratio": float(out_pw["fault_ratio"].max().item()),
        "max_pw_null_score": float(out_pw["null_score"].max().item()),
        "max_pw_chiral_score": float(out_pw["chiral_score"].max().item()),
        "standing_wave_L_max": [float(x) for x in out_sw["maxwell_L"].tolist()],
        "chiral_EB": [float(x) for x in out_ch["chirality"].tolist()],
        "chiral_poynting_mag": [float(x) for x in out_ch["poynting_mag"].tolist()],
        "sensor_fault_ratio_spike_0p35": fault_r,
        "int64_U_x8": [int(x) for x in res_int["U_x8"].tolist()],
        "int64_L_max_x8": [int(x) for x in res_int["L_max_x8"].tolist()],
        "int64_EB_x32": [int(x) for x in res_int["EB_x32"].tolist()],
        "int64_bog_margin_x16": [int(x) for x in res_int["bog_margin_x16"].tolist()],
    }


if __name__ == "__main__":
    dev = "cuda" if torch.cuda.is_available() else "cpu"
    summary = run_unit_tests(dev)
    out_path = Path("reports") / "b16_em_anomaly_detector_f154.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    payload = json.dumps(summary, indent=2, sort_keys=True)
    digest = hashlib.sha256(payload.encode("utf-8")).hexdigest()
    summary["sha256_payload"] = digest
    out_path.write_text(json.dumps(summary, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"Signed report written to {out_path} (sha256={digest[:16]}...)")
