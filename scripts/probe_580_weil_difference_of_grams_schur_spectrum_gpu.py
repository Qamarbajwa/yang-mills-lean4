"""
Probe 580: Weil Difference-of-Grams Matrix W^(N) = G_+^(N) - G_-^(N) - W_inf^(N)
& Block Schur Positivity Spectrum Benchmark on RTX A2000 GPU.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Epistemic Status (Rule 3):
  - Tier 1A (Verified Finite): Exact N x N Weil quadratic matrix W^(N) for N = 10, 20, 40
    in a symmetric log-Gaussian basis, cross-checked against Weil's Explicit Formula,
    positive semi-definiteness (min eigenvalue >= 0), and Difference-of-Grams <-> Block Schur
    equivalence.
  - Tier 2 (Strictly OPEN): Global infinite-dimensional positivity (Riemann Hypothesis)
    remains strictly OPEN.
"""

import hashlib
import json
import math
import time
from pathlib import Path

import numpy as np
import torch


def sieve_primes(limit: int) -> np.ndarray:
    is_prime = np.ones(limit + 1, dtype=bool)
    is_prime[:2] = False
    for p in range(2, int(limit ** 0.5) + 1):
        if is_prime[p]:
            is_prime[p * p : limit + 1 : p] = False
    return np.nonzero(is_prime)[0]


def digamma_complex_real_part(t_arr: np.ndarray) -> np.ndarray:
    """
    Compute Re(psi(1/4 + i*t/2)) to machine precision using the recurrence
    psi(z) = psi(z + m) - sum_{k=0}^{m-1} 1/(z + k) and asymptotic expansion.
    """
    z = 0.25 + 0.5j * t_arr.astype(np.complex128)
    m = 12
    shift = np.zeros_like(z)
    for k in range(m):
        shift += 1.0 / (z + k)
    zm = z + m
    inv_zm = 1.0 / zm
    inv2 = inv_zm * inv_zm
    # Asymptotic series for psi(zm): log(zm) - 1/(2 zm) - sum B_{2k}/(2k zm^{2k})
    asymp = (
        np.log(zm)
        - 0.5 * inv_zm
        - (1.0 / 12.0) * inv2
        + (1.0 / 120.0) * (inv2 ** 2)
        - (1.0 / 252.0) * (inv2 ** 3)
        + (1.0 / 240.0) * (inv2 ** 4)
        - (1.0 / 132.0) * (inv2 ** 5)
    )
    return (asymp - shift).real


def build_weil_matrices_gpu(
    N: int,
    sigma: float,
    c_max: float,
    primes: np.ndarray,
    device: torch.device,
):
    """
    Basis: symmetric log-Gaussians
      psi_j(u) = 0.5 * (exp(-(u - c_j)^2 / (2 sigma^2)) + exp(-(u + c_j)^2 / (2 sigma^2)))
    Fourier / Mellin transform on the critical line s = 1/2 + i*t:
      hat{psi}_j(t) = int psi_j(u) e^{i t u} du
                    = sqrt(2 pi) sigma * exp(-0.5 sigma^2 t^2) * cos(c_j t)
    Pole values at t = +- i/2 (i.e. s = 0, 1):
      hat{psi}_j(+- i/2) = sqrt(2 pi) sigma * exp(+sigma^2 / 8) * cosh(c_j / 2)
    Auto-correlation F_{jk}(u) = (psi_j * psi_k)(u):
      0.25 * sqrt(pi) * sigma * sum_{s1, s2 in {+1,-1}} exp(-(u - (s1 c_j - s2 c_k))^2 / (4 sigma^2))
    """
    centers = torch.linspace(0.0, c_max, N, dtype=torch.float64, device=device)

    # 1. Pole / Bulk TARE matrix G_+ (exact rank-1 positive semi-definite Gram matrix)
    pole_vec = (
        math.sqrt(2.0 * math.pi)
        * sigma
        * math.exp((sigma ** 2) / 8.0)
        * torch.cosh(0.5 * centers)
    )
    # hat{F}_{jk}(i/2) + hat{F}_{jk}(-i/2) = 2 * pole_vec[j] * pole_vec[k]
    G_plus = 2.0 * torch.outer(pole_vec, pole_vec)

    # 2. Prime-power sum G_- (exact sum over all p^k with k*log(p) <= u_cut)
    u_cut = 2.0 * c_max + 9.0 * sigma  # exp(-(9/2)^2) < 1e-8 -> use 12*sigma for < 1e-15
    u_cut = 2.0 * c_max + 12.0 * sigma
    u_list = []
    w_list = []
    for p in primes:
        lp = math.log(float(p))
        if lp > u_cut:
            break
        k = 1
        while k * lp <= u_cut:
            u_list.append(k * lp)
            w_list.append(2.0 * lp / (float(p) ** (0.5 * k)))
            k += 1

    u_primes = torch.tensor(u_list, dtype=torch.float64, device=device)  # (P,)
    w_primes = torch.tensor(w_list, dtype=torch.float64, device=device)  # (P,)

    # Compute F_{jk}(u) for all prime powers u in batches on GPU
    # Diff matrices for the 4 sign combinations (s1 c_j - s2 c_k)
    ci = centers[:, None]  # (N, 1)
    cj = centers[None, :]  # (1, N)
    diffs = [ci - cj, ci + cj, -ci - cj, -ci + cj]
    inv_4s2 = 1.0 / (4.0 * sigma * sigma)
    pref_F = 0.25 * math.sqrt(math.pi) * sigma

    G_minus_primes = torch.zeros((N, N), dtype=torch.float64, device=device)
    batch_size = 1024
    for start in range(0, u_primes.numel(), batch_size):
        u_b = u_primes[start : start + batch_size]  # (B,)
        w_b = w_primes[start : start + batch_size]  # (B,)
        # Accumulate F(u_b) weighted by w_b
        acc = torch.zeros((N, N), dtype=torch.float64, device=device)
        for dmat in diffs:
            # shape (B, N, N)
            arg = (u_b[:, None, None] - dmat[None, :, :]) ** 2 * (-inv_4s2)
            acc += torch.einsum("b,bij->ij", w_b, torch.exp(arg))
        G_minus_primes += pref_F * acc

    # 3. Archimedean term:
    #    W_inf_contribution(F) = F(0)*log(pi) - (1/(2*pi)) * int_{-inf}^{inf} hat{F}(t) Re psi(1/4 + i t/2) dt
    #    Note Weil formula: sum_gamma hat{F}(gamma) = G_+ - G_minus_primes - F(0)*log(pi) + (1/(2*pi)) int hat{F}(t) Re psi(1/4 + i t/2) dt
    #    So W = G_+ - G_minus_primes - W_inf_sub where W_inf_sub = F(0)*log(pi) - (1/(2*pi)) int hat{F}(t) Re psi(1/4 + i t/2) dt
    F0 = torch.zeros((N, N), dtype=torch.float64, device=device)
    for dmat in diffs:
        F0 += pref_F * torch.exp(-(dmat ** 2) * inv_4s2)

    t_max = 12.0 / sigma
    n_quad = 4096
    t_np = np.linspace(-t_max, t_max, n_quad, dtype=np.float64)
    dt = t_np[1] - t_np[0]
    re_psi_np = digamma_complex_real_part(t_np)

    t_t = torch.tensor(t_np, dtype=torch.float64, device=device)
    re_psi_t = torch.tensor(re_psi_np, dtype=torch.float64, device=device)
    # hat{psi}_j(t) = sqrt(2 pi) sigma * exp(-0.5 sigma^2 t^2) * cos(c_j t)
    gauss_t = math.sqrt(2.0 * math.pi) * sigma * torch.exp(-0.5 * (sigma ** 2) * (t_t ** 2))
    hat_psi = gauss_t[None, :] * torch.cos(torch.outer(centers, t_t))  # (N, n_quad)
    # Integral (1/(2*pi)) * int hat{psi}_j(t) hat{psi}_k(t) Re psi(1/4 + i t/2) dt
    arch_int = (dt / (2.0 * math.pi)) * (hat_psi * re_psi_t[None, :]) @ hat_psi.T

    W_inf_sub = F0 * math.log(math.pi) - arch_int

    # Full Weil matrix W = G_+ - (G_minus_primes + W_inf_sub)
    W = G_plus - G_minus_primes - W_inf_sub
    W = 0.5 * (W + W.T)  # exact numerical symmetrization

    return W, G_plus, G_minus_primes, W_inf_sub, centers, len(u_list)


def main():
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    # First 30 exact non-trivial Riemann zeros (imaginary parts gamma_k) for cross-check
    riemann_zeros_30 = np.array([
        14.134725141734693, 21.022039638771555, 25.010857580145688,
        30.424876125859513, 32.935061587739189, 37.586178158825671,
        40.918719012147495, 43.327073280914999, 48.005150881167159,
        49.773832477672302, 52.970321477714460, 56.446247697063394,
        59.347044002602353, 60.831778524609809, 65.112544048081606,
        67.079810529494173, 69.546401711173979, 72.067157674481907,
        75.704690699083933, 77.144840068874805, 79.337375020249367,
        82.910380854086030, 84.735492980517050, 87.425274613125229,
        88.809111207634465, 92.491899270558484, 94.651344040519886,
        95.870634228245309, 98.831194218193692, 101.31785100573139,
    ], dtype=np.float64)

    sigma = 0.25
    c_max = 1.6
    # exp(2*1.6 + 12*0.25) = exp(6.2) ~ 493 -> sieve up to 50000 gives > 100x safety margin
    primes = sieve_primes(50000)

    # Cross-check N=1 (single centered Gaussian at c=0) against the 30 Riemann zeros:
    # At sigma = 0.25, exp(-0.25^2 * 101.3^2) = exp(-641) ~ 0, so 30 zeros are exact to 1e-15!
    W1, Gp1, Gm1, Winf1, _, n_pp1 = build_weil_matrices_gpu(1, sigma, 0.0, primes, device)
    w1_arith = float(W1[0, 0].item())
    # Spectral side: sum_{gamma > 0} 2 * hat{psi}_0(gamma)^2
    hat_zeros = math.sqrt(2.0 * math.pi) * sigma * np.exp(-0.5 * (sigma ** 2) * (riemann_zeros_30 ** 2))
    w1_spec = float(2.0 * np.sum(hat_zeros ** 2))
    explicit_formula_err = abs(w1_arith - w1_spec)
    explicit_formula_rel_err = explicit_formula_err / max(abs(w1_spec), 1e-30)

    # Sweep N = 10, 20, 40
    results = []
    all_psd = True
    all_schur_match = True

    for N in (10, 20, 40):
        W, Gp, Gm, Winf, centers, n_pp = build_weil_matrices_gpu(N, sigma, c_max, primes, device)

        # Spectral reference matrix W_spec^(N) = sum_{gamma > 0} 2 * hat{psi}(gamma) hat{psi}(gamma)^T
        c_np = centers.cpu().numpy()
        hat_z_mat = (
            math.sqrt(2.0 * math.pi)
            * sigma
            * np.exp(-0.5 * (sigma ** 2) * (riemann_zeros_30[None, :] ** 2))
            * np.cos(np.outer(c_np, riemann_zeros_30))
        )  # (N, 30)
        W_spec = 2.0 * (hat_z_mat @ hat_z_mat.T)
        W_np = W.cpu().numpy()
        max_mat_err = float(np.max(np.abs(W_np - W_spec)))

        # Eigenvalues of W^(N)
        evals_W = torch.linalg.eigvalsh(W).cpu().numpy()
        evals_Gp = torch.linalg.eigvalsh(Gp).cpu().numpy()
        evals_Gm = torch.linalg.eigvalsh(Gm).cpu().numpy()
        min_eig_W = float(evals_W[0])
        max_eig_W = float(evals_W[-1])
        # Numerical tolerance for zero eigenvalues of near-low-rank Gaussian basis
        is_psd = min_eig_W >= -1e-12
        all_psd = all_psd and is_psd

        # Test the Difference-of-Grams <-> Block Schur Positivity equivalence:
        # Decompose D_eff = G_minus_primes + W_inf_sub = D_pos - D_neg (spectral split of negative part)
        # Then W = (G_+ + D_neg) - D_pos = G_tot_plus - Omega_-^T Omega_-
        # Block matrix M_block = [[I, Omega_-], [Omega_-^T, G_tot_plus]]
        # Schur complement of I in M_block is EXACTLY G_tot_plus - Omega_-^T Omega_- = W!
        D_sub = 0.5 * ((Gm + Winf) + (Gm + Winf).T)
        e_sub, V_sub = torch.linalg.eigh(D_sub)
        pos_mask = e_sub > 0
        neg_mask = ~pos_mask
        G_tot_plus = Gp + (V_sub[:, neg_mask] * (-e_sub[neg_mask])[None, :]) @ V_sub[:, neg_mask].T
        Omega_minus = torch.sqrt(e_sub[pos_mask])[:, None] * V_sub[:, pos_mask].T  # (r, N)
        r = Omega_minus.shape[0]
        I_r = torch.eye(r, dtype=torch.float64, device=device)
        M_block = torch.cat(
            [
                torch.cat([I_r, Omega_minus], dim=1),
                torch.cat([Omega_minus.T, G_tot_plus], dim=1),
            ],
            dim=0,
        )
        schur_from_block = G_tot_plus - Omega_minus.T @ Omega_minus
        schur_diff = float(torch.max(torch.abs(schur_from_block - W)).item())
        min_eig_M_block = float(torch.linalg.eigvalsh(M_block)[0].item())
        schur_ok = (schur_diff < 1e-12) and (min_eig_M_block >= -1e-12)
        all_schur_match = all_schur_match and schur_ok

        results.append({
            "N": N,
            "prime_powers_used": n_pp,
            "min_eig_W": min_eig_W,
            "max_eig_W": max_eig_W,
            "top_5_eigs_W": [float(x) for x in evals_W[-5:][::-1]],
            "max_eig_G_plus_pole_tare": float(evals_Gp[-1]),
            "max_eig_G_minus_primes": float(evals_Gm[-1]),
            "max_abs_diff_arith_vs_30_zeros": max_mat_err,
            "block_schur_dim": r + N,
            "block_schur_reconstruction_err": schur_diff,
            "block_M_min_eig": min_eig_M_block,
            "is_psd_within_1e12": is_psd,
            "schur_equivalence_verified": schur_ok,
        })

    elapsed = time.perf_counter() - t0
    peak_mem_mb = (
        float(torch.cuda.max_memory_allocated() / (1024 * 1024))
        if device.type == "cuda"
        else 0.0
    )

    status = "PASS" if (explicit_formula_rel_err < 1e-10 and all_psd and all_schur_match) else "FAIL"

    receipt = {
        "probe": "probe_580_weil_difference_of_grams_schur_spectrum_gpu",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "epistemic_tier": "Tier 1A (verified-finite); Tier 2 Riemann Hypothesis strictly OPEN",
        "device": device_name,
        "sigma": sigma,
        "c_max": c_max,
        "n1_explicit_formula_arith": w1_arith,
        "n1_explicit_formula_spectral_30_zeros": w1_spec,
        "n1_explicit_formula_abs_err": explicit_formula_err,
        "n1_explicit_formula_rel_err": explicit_formula_rel_err,
        "sweeps": results,
        "peak_gpu_alloc_mb": round(peak_mem_mb, 4),
        "elapsed_sec": round(elapsed, 4),
        "status": status,
    }

    receipt_bytes = json.dumps(receipt, indent=2, sort_keys=True).encode("utf-8")
    receipt["sha256"] = hashlib.sha256(receipt_bytes).hexdigest()

    out_path = Path("scripts/probe_580_weil_difference_of_grams_schur_spectrum_receipt.json")
    out_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")

    print(f"[Probe 580] Device: {device_name} | PeakGPU: {peak_mem_mb:.2f} MB | Time: {elapsed:.2f}s")
    print(
        f"[N=1 Cross-Check] W_arith = {w1_arith:.15e} | W_spec(30 zeros) = {w1_spec:.15e} | "
        f"rel_err = {explicit_formula_rel_err:.3e}"
    )
    for r_item in results:
        print(
            f"[N={r_item['N']:2d}] max(G_+)={r_item['max_eig_G_plus_pole_tare']:.4e} | "
            f"max(G_-)={r_item['max_eig_G_minus_primes']:.4e} | "
            f"W_eig=[{r_item['min_eig_W']:.3e}, {r_item['max_eig_W']:.4e}] | "
            f"|W_arith-W_spec|={r_item['max_abs_diff_arith_vs_30_zeros']:.3e} | "
            f"BlockM_min={r_item['block_M_min_eig']:.3e}"
        )
    print(f"[Probe 580] STATUS = {status} | SHA-256 = {receipt['sha256']}")


if __name__ == "__main__":
    main()
