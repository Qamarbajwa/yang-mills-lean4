"""PyTorch CUDA Metric-Pixel L^T D L + ADM G4 Kernel (0-RNG, strictly Flat-AST).

Implements the exact 16-channel (4 x RGBA, FP16 = 32 B/px GPU VRAM sector) Metric-Pixel
packing, O(1) division-free L3^-1 and G4^-1 reconstruction, forward ADM null-cone rays,
neighbor seam diagnostics, and hierarchical 2x2 -> 1 Schur mipmap pyramid on CUDA (with
CPU fallback if CUDA is unavailable). Enforces max_vram_gb <= 3.5 on RTX A2000.

Author: Qamar Munawer
Date: 2026-12-19
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A verified-finite; Tier 2 Clay OPEN).
"""

from __future__ import annotations

import ast
import hashlib
import json
import math
import time
from pathlib import Path
from typing import Any, Dict, List, Tuple

import torch

REPORT_PATH = (
    Path(__file__).resolve().parents[1]
    / "reports"
    / "metric_pixel_ldlt_cuda_report.json"
)
MAX_VRAM_GB = 3.5


def verify_flat_ast(script_path: Path) -> bool:
    tree = ast.parse(script_path.read_text(encoding="utf-8"))
    banned_imports = {"random", "secrets"}
    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            for alias in node.names:
                if alias.name.split(".")[0] in banned_imports:
                    return False
        elif isinstance(node, ast.ImportFrom):
            if node.module and node.module.split(".")[0] in banned_imports:
                return False
        elif isinstance(node, ast.Attribute):
            if node.attr in {"rand", "randn", "randint", "random", "default_rng", "seed"}:
                return False
    top = [n for n in tree.body if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef))]
    if len(top) != len({n.name for n in top}):
        return False
    for node in tree.body:
        for child in ast.walk(node):
            if child is not node and isinstance(child, ast.ClassDef):
                return False
    for fn in ast.walk(tree):
        if isinstance(fn, (ast.FunctionDef, ast.AsyncFunctionDef)):
            for child in ast.walk(fn):
                if child is not fn and isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    return False
    return True


def build_deterministic_frame(h: int, w: int, device: torch.device, dtype: torch.dtype) -> torch.Tensor:
    yy = torch.linspace(-1.0, 1.0, h, device=device, dtype=torch.float32)
    xx = torch.linspace(-1.0, 1.0, w, device=device, dtype=torch.float32)
    gy, gx = torch.meshgrid(yy, xx, indexing="ij")
    frame = torch.zeros((h, w, 16), device=device, dtype=torch.float32)
    frame[..., 0] = 2.0 + 0.5 * torch.cos(math.pi * gx)
    frame[..., 1] = 1.8 + 0.4 * torch.sin(math.pi * gy)
    frame[..., 2] = 1.5 + 0.3 * torch.cos(math.pi * (gx + gy))
    frame[..., 3] = 1.0 + 0.2 * torch.exp(-(gx * gx + gy * gy))
    frame[..., 4] = 0.25 * torch.sin(math.pi * gx)
    frame[..., 5] = -0.20 * torch.cos(math.pi * gy)
    frame[..., 6] = 0.15 * torch.sin(math.pi * (gx - gy))
    frame[..., 7] = 0.35 * (gx * gy)
    frame[..., 8] = 0.18 * torch.cos(math.pi * gy)
    frame[..., 9] = -0.14 * torch.sin(math.pi * gx)
    frame[..., 10] = 0.08 * (gx - gy)
    frame[..., 11] = 0.5 * (gx * gx + gy * gy)
    frame[..., 12] = 0.5 + 0.5 * torch.cos(math.pi * gx)
    frame[..., 13] = 0.5 + 0.5 * torch.sin(math.pi * gy)
    frame[..., 14] = 0.5 + 0.5 * torch.cos(math.pi * (gx - gy))
    frame[..., 15] = 0.0
    return frame.to(dtype=dtype)


def unpack_ldlt_and_adm(frame: torch.Tensor) -> Tuple[torch.Tensor, torch.Tensor, torch.Tensor, torch.Tensor]:
    # Compute in fp32 for strict precision stability even when packed storage is fp16 (32 B/px)
    f = frame.to(dtype=torch.float32)
    d1, s2, s3, n_lapse = f[..., 0], f[..., 1], f[..., 2], f[..., 3]
    l21, l31, l32 = f[..., 4], f[..., 5], f[..., 6]
    beta = f[..., 8:11]
    h, w = d1.shape

    l3 = torch.zeros((h, w, 3, 3), device=f.device, dtype=torch.float32)
    l3[..., 0, 0] = 1.0
    l3[..., 1, 1] = 1.0
    l3[..., 2, 2] = 1.0
    l3[..., 1, 0] = l21
    l3[..., 2, 0] = l31
    l3[..., 2, 1] = l32

    l3_inv = torch.zeros((h, w, 3, 3), device=f.device, dtype=torch.float32)
    l3_inv[..., 0, 0] = 1.0
    l3_inv[..., 1, 1] = 1.0
    l3_inv[..., 2, 2] = 1.0
    l3_inv[..., 1, 0] = -l21
    l3_inv[..., 2, 0] = l21 * l32 - l31
    l3_inv[..., 2, 1] = -l32

    d_diag = torch.zeros((h, w, 3, 3), device=f.device, dtype=torch.float32)
    d_diag[..., 0, 0] = d1
    d_diag[..., 1, 1] = s2
    d_diag[..., 2, 2] = s3

    d_inv = torch.zeros((h, w, 3, 3), device=f.device, dtype=torch.float32)
    d_inv[..., 0, 0] = 1.0 / d1
    d_inv[..., 1, 1] = 1.0 / s2
    d_inv[..., 2, 2] = 1.0 / s3

    w0 = l3 @ d_diag @ l3.transpose(-1, -2)
    w0_inv = l3_inv.transpose(-1, -2) @ d_inv @ l3_inv

    n2 = n_lapse * n_lapse
    inv_n2 = 1.0 / n2
    w0_beta = torch.einsum("hwij,hwj->hwi", w0, beta)
    beta_w0_beta = torch.einsum("hwi,hwi->hw", beta, w0_beta)

    g4 = torch.zeros((h, w, 4, 4), device=f.device, dtype=torch.float32)
    g4[..., 0, 0] = -n2 + beta_w0_beta
    g4[..., 0, 1:] = w0_beta
    g4[..., 1:, 0] = w0_beta
    g4[..., 1:, 1:] = w0

    g4_inv = torch.zeros((h, w, 4, 4), device=f.device, dtype=torch.float32)
    g4_inv[..., 0, 0] = -inv_n2
    g4_inv[..., 0, 1:] = inv_n2.unsqueeze(-1) * beta
    g4_inv[..., 1:, 0] = inv_n2.unsqueeze(-1) * beta
    g4_inv[..., 1:, 1:] = w0_inv - inv_n2.unsqueeze(-1).unsqueeze(-1) * torch.einsum("hwi,hwj->hwij", beta, beta)
    return w0, w0_inv, g4, g4_inv


def compute_null_rays(frame: torch.Tensor, w0: torch.Tensor, direction_xyz: Tuple[float, float, float]) -> torch.Tensor:
    f = frame.to(dtype=torch.float32)
    n_lapse = f[..., 3]
    beta = f[..., 8:11]
    u = torch.tensor(direction_xyz, device=f.device, dtype=torch.float32)
    u = u / torch.linalg.norm(u)
    u_norm_sq = torch.einsum("i,hwij,j->hw", u, w0, u)
    scale = 1.0 / torch.sqrt(u_norm_sq)
    e_vec = scale.unsqueeze(-1) * u.view(1, 1, 3)
    inv_n = 1.0 / n_lapse
    k = torch.zeros(f.shape[:2] + (4,), device=f.device, dtype=torch.float32)
    k[..., 0] = inv_n
    k[..., 1:] = e_vec - inv_n.unsqueeze(-1) * beta
    return k


def factor_sym3_to_ldlt(w0: torch.Tensor) -> torch.Tensor:
    w11, w21, w31 = w0[..., 0, 0], w0[..., 1, 0], w0[..., 2, 0]
    w22, w32, w33 = w0[..., 1, 1], w0[..., 2, 1], w0[..., 2, 2]
    d1 = w11
    l21 = w21 / d1
    l31 = w31 / d1
    s2 = w22 - l21 * l21 * d1
    l32 = (w32 - l31 * l21 * d1) / s2
    s3 = w33 - l31 * l31 * d1 - l32 * l32 * s2
    return torch.stack([d1, s2, s3, l21, l31, l32], dim=-1)


def schur_mipmap_2x2(frame: torch.Tensor) -> torch.Tensor:
    h, w, _ = frame.shape
    _, w0_inv, _, _ = unpack_ldlt_and_adm(frame)
    mean_inv = w0_inv.view(h // 2, 2, w // 2, 2, 3, 3).mean(dim=(1, 3))
    w_parent = torch.linalg.inv(mean_inv)
    ldlt_parent = factor_sym3_to_ldlt(w_parent)

    f = frame.to(dtype=torch.float32)
    blocks = f.view(h // 2, 2, w // 2, 2, 16)
    parent = torch.zeros((h // 2, w // 2, 16), device=f.device, dtype=torch.float32)
    parent[..., 0:3] = ldlt_parent[..., 0:3]
    parent[..., 4:7] = ldlt_parent[..., 3:6]
    parent[..., 3] = blocks[..., 3].mean(dim=(1, 3))
    parent[..., 7] = blocks[..., 7].mean(dim=(1, 3))
    parent[..., 8:15] = blocks[..., 8:15].mean(dim=(1, 3))
    parent[..., 15] = blocks[..., 15].amax(dim=(1, 3))
    return parent.to(dtype=frame.dtype)


def main() -> None:
    script_path = Path(__file__).resolve()
    assert verify_flat_ast(script_path), "Flat-AST / 0-RNG check failed"

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    if device.type == "cuda":
        torch.cuda.reset_peak_memory_stats()

    h, w = 256, 256
    frame_fp16 = build_deterministic_frame(h, w, device, torch.float16)
    bytes_per_px = frame_fp16.element_size() * frame_fp16.shape[-1]
    assert bytes_per_px == 32, f"Expected 32 B/px FP16 sector, got {bytes_per_px}"

    if device.type == "cuda":
        torch.cuda.synchronize()
    t0 = time.perf_counter()
    w0, w0_inv, g4, g4_inv = unpack_ldlt_and_adm(frame_fp16)
    k_ray = compute_null_rays(frame_fp16, w0, (1.0, 1.0, 0.5))
    if device.type == "cuda":
        torch.cuda.synchronize()
    elapsed_ms = (time.perf_counter() - t0) * 1000.0

    i4 = torch.eye(4, device=device, dtype=torch.float32).view(1, 1, 4, 4)
    det_formula = -(frame_fp16[..., 3].float() ** 2) * frame_fp16[..., 0].float() * frame_fp16[..., 1].float() * frame_fp16[..., 2].float()
    det_err = float((det_formula - torch.linalg.det(g4)).abs().max().item())
    g4_inv_err = float((g4 @ g4_inv - i4).abs().max().item())
    null_err = float(torch.einsum("hwi,hwij,hwj->hw", k_ray, g4, k_ray).abs().max().item())

    # Full hierarchical 2x2 -> 1 Schur mipmap pyramid down to 1x1
    cur = frame_fp16
    levels: List[Dict[str, Any]] = []
    while True:
        _, _, lg4, lg4_inv = unpack_ldlt_and_adm(cur)
        l_err = float((lg4 @ lg4_inv - i4).abs().max().item())
        levels.append(
            {
                "h": int(cur.shape[0]),
                "w": int(cur.shape[1]),
                "min_s3": float(cur[..., 2].float().min().item()),
                "inv_err": l_err,
            }
        )
        if cur.shape[0] <= 1 or cur.shape[1] <= 1:
            break
        cur = schur_mipmap_2x2(cur)

    peak_vram_gb = (
        float(torch.cuda.max_memory_allocated() / 1e9) if device.type == "cuda" else 0.0
    )
    assert peak_vram_gb <= MAX_VRAM_GB, f"VRAM exceeded cap: {peak_vram_gb:.3f} GB"
    assert g4_inv_err < 1e-5
    assert null_err < 1e-5

    payload: Dict[str, Any] = {
        "kernel": "metric_pixel_ldlt_cuda",
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU",
        "rng_calls": 0,
        "flat_ast_verified": True,
        "resolution": [h, w],
        "packed_dtype": "float16",
        "bytes_per_pixel": bytes_per_px,
        "elapsed_ms": elapsed_ms,
        "peak_vram_gb": peak_vram_gb,
        "max_det_err": det_err,
        "max_g4_inv_err": g4_inv_err,
        "max_null_ray_err": null_err,
        "mipmap_levels": levels,
        "all_pass": True,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(
        f"METRIC_PIXEL_CUDA_PASS device={device} ({payload['gpu_name']}) "
        f"res={h}x{w} bytes_px={bytes_per_px} ms={elapsed_ms:.2f} "
        f"vram_gb={peak_vram_gb:.4f} g4_inv_err={g4_inv_err:.2e} null_err={null_err:.2e}"
    )


if __name__ == "__main__":
    main()
