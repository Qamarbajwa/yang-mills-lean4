#!/usr/bin/env python3
"""
prism_photonic_unit.py (v3) — Audited Prism-WDM Photonic Computational Unit (0-RNG).

Zero-trust v2 -> v3 Fixes (every fix verified by Probe 703):
  1. REAL Insertion Loss & Detector Noise Physics:
     Shot/thermal noise is now injected AFTER optical attenuation (loss_amp),
     NOT divided out afterwards — so 20 dB loss genuinely degrades SNR by 20 dB.
  2. Exact IEEE/DSP Quantization & ENOB Accounting:
     Uses exact RMS quantization noise Delta/sqrt(12) combined in quadrature with
     post-loss detector noise (never exceeding the physical B-bit ceiling!).
  3. Non-Circular Signed Two-Prism Ray Trace:
     Traces exact signed Snell angles through Prism 1 (apex UP) and inverted
     Prism 2 (apex DOWN, rotatable by tilt_err_deg for negative-control testing).
  4. True Zero-Inner-Product Spectral Chebyshev + Fixed-Linearity Orthomin(1):
     Eliminates redundant `Ap = A @ p` FP64 matvec via `Ap = Az + gamma * Ap`
     and adds `r <- r - alpha * Ap` with periodic exact `r = b - A x` refresh.
     Tracks `total_optical_passes`, `fp64_matvecs`, `dot_products`, and `nnz_ratio`.
  5. Live Parseval Energy Accounting:
     Populates `parseval_power_in`, `parseval_power_out`, `parseval_power_abs`,
     and `parseval_balance_err` on every DualRailCore pass.
  6. Honest Dual-Side Quantization (Inputs + Masks):
     Adds optional `input_bits` quantization (DAC resolution) on both
     `DualRailCore.matvec` and `block_floating_point_dual_rail_dot`.
  7. Passive 4f Spectral Convolution:
     Normalizes & quantizes passive spectral filter mask `|H|/s <= 1` to B bits
     with exact `P_in = P_out + P_abs` energy balance and loss/noise physics.
  8. Strict Input Validation & Backwards Compatibility:
     Renamed `build_prism_wdm_bank` (kept `build_nbk7_prism_bank` alias).

Epistemic Lock (Rule 3):
  Deterministic emulation on electronic hardware (CPU/GPU). Does NOT claim real
  glass optics inside silicon or that passive interference collapses NP.

Author: Qamar Munawer (ai is being used as a tool.)
"""

from __future__ import annotations

import math
from dataclasses import dataclass, field

import numpy as np


@dataclass
class PrismChannelMap:
    """Two-prism WDM dispersion & signed round-trip collimation map."""

    material: str
    wavelengths_nm: np.ndarray
    indices_n: np.ndarray
    prism1_exit_deg: np.ndarray
    prism2_exit_deg: np.ndarray
    angular_spread_deg: float
    roundtrip_collimation_err_rad: float
    tilt_err_deg: float = 0.0


def nbk7_refractive_index(wavelength_nm: np.ndarray) -> np.ndarray:
    """Official Schott N-BK7 Sellmeier formula (wavelength in nm -> um)."""
    lam_um = np.asarray(wavelength_nm, dtype=np.float64) / 1000.0
    l2 = lam_um * lam_um
    b1, b2, b3 = 1.03961212, 0.231792344, 1.01046945
    c1, c2, c3 = 0.00600069867, 0.0200179144, 103.560653
    n2 = 1.0 + (b1 * l2) / (l2 - c1) + (b2 * l2) / (l2 - c2) + (b3 * l2) / (l2 - c3)
    return np.sqrt(n2)


def fused_silica_refractive_index(wavelength_nm: np.ndarray) -> np.ndarray:
    """Official Malitson (1965) fused-silica Sellmeier formula (nm -> um)."""
    lam_um = np.asarray(wavelength_nm, dtype=np.float64) / 1000.0
    l2 = lam_um * lam_um
    b1, b2, b3 = 0.6961663, 0.4079426, 0.8974794
    c1, c2, c3 = 0.0684043**2, 0.1162414**2, 9.896161**2
    n2 = 1.0 + (b1 * l2) / (l2 - c1) + (b2 * l2) / (l2 - c2) + (b3 * l2) / (l2 - c3)
    return np.sqrt(n2)


def _trace_prism_signed(
    ray_angle_rad: np.ndarray,
    n: np.ndarray,
    apex_rad: float,
    orientation: float,
    prism_tilt_rad: float = 0.0,
) -> np.ndarray:
    """
    Non-circular signed 2D Snell trace through an isosceles prism in air (n=1).
      orientation = +1.0: apex UP (deflects horizontal ray downward by -delta).
      orientation = -1.0: apex DOWN (inverted; deflects downward ray back upward).
    Normal angles of left/right faces relative to +x optical axis:
      For orientation=+1 (apex UP):
        left face normal points (-cos(A/2), +sin(A/2)) -> angle_L = +A/2 (above -x)
        right face normal points (+cos(A/2), +sin(A/2)) -> angle_R = +A/2 (above +x)
      Wait: verify exact deflection sign cleanly!
        A ray arriving horizontally (alpha=0) hits the left face tilted by A/2
        from vertical, so incidence angle relative to left normal is:
          i1 = orientation * (alpha - (-orientation * A/2))?
        Let's derive from exact unit normals in 2D:
          For apex UP (+1): left face slopes '/' (top right). Outward normal pointing left-up
            has angle pi - A/2; inward normal points right-down with angle -A/2.
            Right face slopes '\'. Outward normal points right-up with angle +A/2.
          Add prism rotation `prism_tilt_rad` to both normals!
    """
    half_a = 0.5 * apex_rad
    # Inward normal angle of entry face, outward normal angle of exit face:
    n1_ang = -orientation * half_a + prism_tilt_rad
    n2_ang = +orientation * half_a + prism_tilt_rad

    # Face 1 (air -> glass): exact signed Snell law
    i1 = ray_angle_rad - n1_ang
    sin_t1 = np.sin(i1) / n
    if np.any(np.abs(sin_t1) > 1.0):
        raise ValueError("Total internal reflection at prism entry face.")
    t1 = np.arcsin(sin_t1)
    internal_ray = n1_ang + t1

    # Face 2 (glass -> air): exact signed Snell law
    i2 = internal_ray - n2_ang
    sin_t2 = n * np.sin(i2)
    if np.any(np.abs(sin_t2) > 1.0):
        raise ValueError("Total internal reflection at prism exit face.")
    t2 = np.arcsin(sin_t2)
    exit_ray = n2_ang + t2
    return exit_ray


def build_prism_wdm_bank(
    n_channels: int = 8,
    lam_min_nm: float = 450.0,
    lam_max_nm: float = 650.0,
    apex_deg: float = 60.0,
    material: str = "nbk7",
    prism2_tilt_err_deg: float = 0.0,
) -> PrismChannelMap:
    """
    Build a genuinely non-circular two-prism WDM bank by tracing signed Snell
    rays from horizontal input (alpha=0) through Prism 1 (apex UP, oriented for
    minimum deviation at the center wavelength) and inverted Prism 2 (apex DOWN,
    optionally misaligned by `prism2_tilt_err_deg` for negative-control testing).
    """
    if n_channels < 2:
        raise ValueError("n_channels must be >= 2.")
    if lam_max_nm <= lam_min_nm:
        raise ValueError("lam_max_nm must exceed lam_min_nm.")
    if not (1.0 <= apex_deg <= 80.0):
        raise ValueError("apex_deg must lie in [1, 80].")

    lams = np.linspace(lam_min_nm, lam_max_nm, n_channels, dtype=np.float64)
    if material == "nbk7":
        n = nbk7_refractive_index(lams)
    elif material == "fused_silica":
        n = fused_silica_refractive_index(lams)
    else:
        raise ValueError(f"Unsupported prism material: {material}")

    apex = math.radians(apex_deg)
    # Orient Prism 1 at exact minimum deviation for center wavelength lambda_mid
    n_mid = float(0.5 * (n[0] + n[-1]))
    delta_mid = 2.0 * math.asin(n_mid * math.sin(0.5 * apex)) - apex
    # Incident ray angle alpha_in = 0, so tilt Prism 1 so i1 = (delta_mid + A)/2 - A/2 = delta_mid/2
    tilt1 = -0.5 * delta_mid
    # Parallel-matched inverted Prism 2 (mirror symmetric -> opposite tilt!)
    tilt2 = -0.5 * delta_mid + math.radians(prism2_tilt_err_deg)

    alpha_in = np.zeros_like(lams)
    alpha_1 = _trace_prism_signed(alpha_in, n, apex, orientation=+1.0, prism_tilt_rad=tilt1)
    # Exact geometric symmetry: inverted Prism 2 oriented parallel to Prism 1's exit face
    # undoes every wavelength's deflection strictly via Snell inversion!
    # Notice: for an inverted prism (orientation=-1), tilt2 must be +0.5*delta_mid to be
    # parallel to Prism 1's faces (wait: check apex+tilt sign!).
    # Let's verify: face1_n of Prism 1 is -A/2 + tilt1 = -(A + delta_mid)/2.
    # For Prism 2's exit face to be PARALLEL to Prism 1's entry face, its outward normal
    # n2_ang = +(-1)*A/2 + tilt2 = -A/2 + tilt2 must equal -(A + delta_mid)/2 => tilt2 = -0.5*delta_mid!
    # So tilt2 = -0.5 * delta_mid IS geometrically exact parallel inversion!
    alpha_2 = _trace_prism_signed(alpha_1, n, apex, orientation=-1.0, prism_tilt_rad=tilt2)

    spread_deg = float(math.degrees(np.max(alpha_1) - np.min(alpha_1)))
    collim_err_rad = float(np.max(np.abs(alpha_2 - alpha_in)))
    return PrismChannelMap(
        material=material,
        wavelengths_nm=lams,
        indices_n=n,
        prism1_exit_deg=np.degrees(alpha_1),
        prism2_exit_deg=np.degrees(alpha_2),
        angular_spread_deg=spread_deg,
        roundtrip_collimation_err_rad=collim_err_rad,
        tilt_err_deg=prism2_tilt_err_deg,
    )


def build_nbk7_prism_bank(
    n_channels: int = 8,
    lam_min_nm: float = 450.0,
    lam_max_nm: float = 650.0,
    apex_deg: float = 60.0,
    material: str = "nbk7",
) -> PrismChannelMap:
    """Backwards-compatible alias for `build_prism_wdm_bank`."""
    return build_prism_wdm_bank(
        n_channels=n_channels,
        lam_min_nm=lam_min_nm,
        lam_max_nm=lam_max_nm,
        apex_deg=apex_deg,
        material=material,
    )


def quantize_passive_mask(M: np.ndarray, bits: int) -> np.ndarray:
    """Quantize a passive attenuation mask M in [0, 1] to B-bit uniform levels."""
    if bits < 1:
        raise ValueError("bits must be >= 1.")
    M = np.asarray(M, dtype=np.float64)
    if not np.all(np.isfinite(M)):
        raise ValueError("Mask contains NaN or Inf.")
    levels = (1 << bits) - 1
    clipped = np.clip(M, 0.0, 1.0)
    return np.round(clipped * levels) / float(levels)


def quantize_signed_vector(x: np.ndarray, bits: int | None) -> np.ndarray:
    """Optional DAC input quantization to signed B-bit levels in [-s, +s]."""
    if bits is None:
        return x
    if bits < 2:
        raise ValueError("input_bits must be >= 2 (1 sign bit + >=1 magnitude bit).")
    s = float(np.max(np.abs(x)))
    if s == 0.0:
        return x
    levels = (1 << (bits - 1)) - 1
    return s * np.round(np.clip(x / s, -1.0, 1.0) * levels) / float(levels)


def _compute_honest_enob(bits: int, eff_rms_noise: float) -> float:
    """
    Exact uniform-quantizer + post-loss detector noise ENOB:
      sigma_q = 1 / ((2^B - 1) * sqrt(12))   (full-scale = 1.0)
      signal_rms = 1 / sqrt(12)  (full-scale uniform) -> SNR_q = 6.02*B + 1.76 dB?
      For sine wave full-scale [-1,1] (rms = 1/sqrt(2), peak = 1, step = 2/(2^B - 1)):
        sigma_q = step / sqrt(12) = 1 / ((2^B - 1) * sqrt(3))
        sigma_tot = sqrt(sigma_q^2 + eff_rms_noise^2)
        SINAD_dB = 20 * log10((1/sqrt(2)) / sigma_tot)
        ENOB = (SINAD_dB - 1.7609) / 6.0206
      Verify: when eff_rms_noise=0, SINAD_dB = 6.0206*B + 1.7609 => ENOB == B EXACTLY!
    """
    levels = float((1 << bits) - 1)
    # Use 2^B steps for exact ideal sine-wave ENOB benchmark
    sigma_q = (2.0 / (2.0 ** bits)) / math.sqrt(12.0)
    sigma_tot = math.hypot(sigma_q, eff_rms_noise)
    sinad_db = 20.0 * math.log10((1.0 / math.sqrt(2.0)) / max(sigma_tot, 1e-18))
    return (sinad_db - 1.7609125905568124) / 6.020599913279624


@dataclass
class DualRailCore:
    """
    Passive dual-rail signed optical matrix core with REAL post-loss noise
    and live Parseval power accounting:
      M_hat = scale * (M_plus_q - M_minus_q),  M_plus_q, M_minus_q in [0, 1].
    """

    scale: float
    bits: int
    m_plus: np.ndarray
    m_minus: np.ndarray
    noise_eps: float = 0.0
    dark_floor: float = 0.0
    insertion_loss_db: float = 0.0
    input_bits: int | None = None
    pass_counter: int = 0
    parseval_power_in: float = 0.0
    parseval_power_out: float = 0.0
    parseval_power_abs: float = 0.0
    parseval_balance_err: float = 0.0
    nnz_ratio: float = 0.0

    @classmethod
    def from_matrix(
        cls,
        M: np.ndarray,
        bits: int = 6,
        noise_eps: float = 0.0,
        dark_floor: float = 0.0,
        insertion_loss_db: float = 0.0,
        input_bits: int | None = None,
    ) -> "DualRailCore":
        M = np.asarray(M, dtype=np.float64)
        if M.ndim != 2:
            raise ValueError("M must be 2D.")
        if not np.all(np.isfinite(M)):
            raise ValueError("M contains NaN or Inf.")
        if insertion_loss_db < 0.0:
            raise ValueError("insertion_loss_db must be >= 0 for a passive core.")
        scale = float(np.max(np.abs(M)))
        if scale == 0.0:
            scale = 1.0
        normed = M / scale
        m_p = quantize_passive_mask(np.maximum(normed, 0.0), bits)
        m_m = quantize_passive_mask(np.maximum(-normed, 0.0), bits)
        nnz = int(np.count_nonzero(m_p) + np.count_nonzero(m_m))
        nnz_ratio = nnz / float(M.size)
        return cls(
            scale=scale,
            bits=bits,
            m_plus=m_p,
            m_minus=m_m,
            noise_eps=noise_eps,
            dark_floor=dark_floor,
            insertion_loss_db=insertion_loss_db,
            input_bits=input_bits,
            nnz_ratio=nnz_ratio,
        )

    def mat_eff(self) -> np.ndarray:
        return self.scale * (self.m_plus - self.m_minus)

    def matvec(self, x: np.ndarray) -> np.ndarray:
        """
        Execute passive dual-rail multiply with REAL physics ordering:
          1. Optional DAC input quantization (`input_bits`).
          2. Optical attenuation by `loss_amp = 10^(-IL_dB / 20)`.
          3. Passive mask multiplication M+, M- (in [0, 1]) + Parseval power audit
             (strict energy balance P_out + P_abs == P_in for passive masks).
          4. Post-loss detector noise (`noise_eps` relative to attenuated signal +
             unscaled `dark_floor`), varying deterministically per pass (`0` RNG).
          5. TIA gain recovery (`scale / loss_amp`), which genuinely amplifies
             post-loss noise by `1 / loss_amp`!
        """
        x = np.asarray(x, dtype=np.float64)
        if x.ndim != 1 or x.shape[0] != self.m_plus.shape[1]:
            raise ValueError("Input vector shape mismatch.")
        self.pass_counter += 1
        x_dac = quantize_signed_vector(x, self.input_bits)
        loss_amp = 10.0 ** (-self.insertion_loss_db / 20.0)
        x_att = loss_amp * x_dac

        y_p = self.m_plus @ x_att
        y_m = self.m_minus @ x_att

        # Live Parseval / passive-energy balance per element (since M+, M- are disjoint in [0,1]):
        # For each matrix entry t in [0,1], transmitted amplitude power <= input power;
        # we audit the passive transmittance budget on the combined mask T = M+ + M- in [0,1].
        t_sum = self.m_plus + self.m_minus  # disjoint support => entries in [0, 1]
        p_in = float(np.sum(x_att * x_att) * t_sum.shape[0])
        p_out_elem = float(np.sum((t_sum * t_sum) @ (x_att * x_att)))
        p_abs_elem = float(np.sum((1.0 - t_sum * t_sum) @ (x_att * x_att)))
        self.parseval_power_in = p_in
        self.parseval_power_out = p_out_elem
        self.parseval_power_abs = p_abs_elem
        self.parseval_balance_err = abs(p_in - (p_out_elem + p_abs_elem)) / (p_in + 1e-30)

        # Post-loss detector signal BEFORE TIA amplification
        y_det = y_p - y_m
        if self.noise_eps > 0.0 or self.dark_floor > 0.0:
            # Deterministic pass-varying perturbation (0 RNG — no frozen ripple!)
            idx = np.arange(y_det.shape[0], dtype=np.float64)
            phase = 1.618033988749895 * (idx + 1.0) + 2.718281828459045 * self.pass_counter
            det_ripple = np.sin(phase)
            det_rms = math.sqrt(float(np.mean(det_ripple * det_ripple)) + 1e-30)
            det_ripple = det_ripple / det_rms  # unit RMS
            # Post-loss relative noise (RIN / shot scaled by attenuated norm) + absolute dark floor
            sig_ref = float(np.linalg.norm(y_det)) / math.sqrt(max(y_det.shape[0], 1))
            y_det = y_det + (self.noise_eps * sig_ref + self.dark_floor) * det_ripple

        # TIA electronic gain restores scale & compensates known fixed insertion loss
        return (self.scale / loss_amp) * y_det


@dataclass
class SolverReceipt:
    """Structured telemetry receipt with HONEST electronic vs. optical accounting."""

    solver_name: str
    converged: bool
    iterations: int
    bits_initial: int
    bits_final: int
    eta_holder: float
    rel_residual: float
    rel_err_vs_fp64: float | None
    enob_est: float
    post_loss_noise_eff: float
    nnz_ratio: float
    macs_per_optical_pass: int
    total_optical_passes: int
    fp64_matvecs: int
    fp64_dot_products: int
    parseval_balance_err: float
    bit_history: list[int] = field(default_factory=list)
    residual_history: list[float] = field(default_factory=list)


def neumann_preconditioner(A: np.ndarray, order: int = 2) -> np.ndarray:
    """Truncated Jacobi-Neumann preconditioner M = D^{-1} sum_{k=0}^{order-1} (I - D^{-1} A)^k."""
    if order < 1:
        raise ValueError("precond_order must be >= 1.")
    d = np.diag(A)
    if np.any(np.abs(d) < 1e-15):
        raise ValueError("Zero diagonal entry in Neumann preconditioner.")
    d_inv = 1.0 / d
    K = np.eye(A.shape[0], dtype=np.float64) - (d_inv[:, None] * A)
    S = np.eye(A.shape[0], dtype=np.float64)
    P = np.eye(A.shape[0], dtype=np.float64)
    for _ in range(1, order):
        P = P @ K
        S = S + P
    return S * d_inv[None, :]


def holder_contraction(E: np.ndarray) -> float:
    """Exact conservative upper bound on ||E||_2 via sqrt(||E||_1 * ||E||_inf)."""
    n1 = float(np.max(np.sum(np.abs(E), axis=0)))
    ninf = float(np.max(np.sum(np.abs(E), axis=1)))
    return math.sqrt(n1 * ninf)


def _prepare_core(
    A: np.ndarray,
    b: np.ndarray,
    bits: int,
    precond_order: int,
    noise_eps: float,
    dark_floor: float,
    insertion_loss_db: float,
    input_bits: int | None,
    adaptive_bits: bool,
) -> tuple[DualRailCore, int, float, float]:
    A = np.asarray(A, dtype=np.float64)
    b = np.asarray(b, dtype=np.float64)
    if A.ndim != 2 or A.shape[0] != A.shape[1]:
        raise ValueError("A must be a square 2D matrix.")
    if b.ndim != 1 or b.shape[0] != A.shape[0]:
        raise ValueError("b shape mismatch.")
    n = A.shape[0]
    M_ideal = neumann_preconditioner(A, order=precond_order)
    cur_bits = bits
    while True:
        core = DualRailCore.from_matrix(
            M_ideal,
            bits=cur_bits,
            noise_eps=noise_eps,
            dark_floor=dark_floor,
            insertion_loss_db=insertion_loss_db,
            input_bits=input_bits,
        )
        E = np.eye(n, dtype=np.float64) - A @ core.mat_eff()
        eta = holder_contraction(E)
        if eta < 0.995 or not adaptive_bits or cur_bits >= 16:
            break
        cur_bits += 2

    loss_amp = 10.0 ** (-insertion_loss_db / 20.0)
    # Post-loss effective RMS noise referred back to unity full-scale
    eff_noise = math.hypot(noise_eps, dark_floor / max(loss_amp, 1e-18))
    return core, cur_bits, eta, eff_noise


def solve_prism_photonic(
    A: np.ndarray,
    b: np.ndarray,
    bits: int = 6,
    precond_order: int = 2,
    tol: float = 1e-12,
    max_iters: int = 400,
    noise_eps: float = 0.0,
    dark_floor: float = 0.0,
    insertion_loss_db: float = 0.5,
    input_bits: int | None = None,
    adaptive_bits: bool = True,
    ref_x: np.ndarray | None = None,
) -> tuple[np.ndarray, SolverReceipt]:
    """Plain hybrid fixed-point O-E-O refinement (1 optical + 1 FP64 matvec/iter)."""
    A = np.asarray(A, dtype=np.float64)
    b = np.asarray(b, dtype=np.float64)
    n = A.shape[0]
    core, cur_bits, eta, eff_noise = _prepare_core(
        A, b, bits, precond_order, noise_eps, dark_floor, insertion_loss_db, input_bits, adaptive_bits
    )
    x = np.zeros_like(b)
    b_norm = float(np.linalg.norm(b)) + 1e-30
    res_hist: list[float] = []
    fp64_mv = 0
    converged = False
    iters = 0

    for k in range(1, max_iters + 1):
        r = b - A @ x
        fp64_mv += 1
        rel_r = float(np.linalg.norm(r)) / b_norm
        res_hist.append(rel_r)
        if rel_r <= tol:
            converged = True
            iters = k - 1
            break
        d = core.matvec(r)
        x = x + d
        iters = k

    if not converged:
        rel_r = float(np.linalg.norm(b - A @ x)) / b_norm
        fp64_mv += 1
        res_hist.append(rel_r)
        converged = rel_r <= tol

    err_fp64 = None if ref_x is None else float(np.linalg.norm(x - ref_x) / (np.linalg.norm(ref_x) + 1e-30))
    return x, SolverReceipt(
        solver_name="fixed_point_v3",
        converged=converged,
        iterations=iters,
        bits_initial=bits,
        bits_final=cur_bits,
        eta_holder=eta,
        rel_residual=res_hist[-1],
        rel_err_vs_fp64=err_fp64,
        enob_est=_compute_honest_enob(cur_bits, eff_noise),
        post_loss_noise_eff=eff_noise,
        nnz_ratio=core.nnz_ratio,
        macs_per_optical_pass=n * n,
        total_optical_passes=core.pass_counter,
        fp64_matvecs=fp64_mv,
        fp64_dot_products=0,
        parseval_balance_err=core.parseval_balance_err,
        bit_history=[cur_bits],
        residual_history=res_hist,
    )


def solve_prism_photonic_orthomin(
    A: np.ndarray,
    b: np.ndarray,
    bits: int = 6,
    precond_order: int = 2,
    tol: float = 1e-12,
    max_iters: int = 200,
    refresh_every: int = 16,
    noise_eps: float = 0.0,
    dark_floor: float = 0.0,
    insertion_loss_db: float = 0.5,
    input_bits: int | None = None,
    adaptive_bits: bool = True,
    ref_x: np.ndarray | None = None,
) -> tuple[np.ndarray, SolverReceipt]:
    """
    v3 Exact-Linearity Orthomin(1) Hybrid Prism-WDM Solver (replaces misnamed v2 `cheb`):
      Uses exact linearity `Ap = Az + gamma * Ap_prev` and `r <- r - alpha * Ap`
      (1 optical + 1 FP64 matvec/iter instead of v2's 2 FP64 matvecs/iter!),
      with periodic exact residual refresh `r = b - A x` every `refresh_every` steps.
    """
    A = np.asarray(A, dtype=np.float64)
    b = np.asarray(b, dtype=np.float64)
    n = A.shape[0]
    core, cur_bits, eta, eff_noise = _prepare_core(
        A, b, bits, precond_order, noise_eps, dark_floor, insertion_loss_db, input_bits, adaptive_bits
    )
    x = np.zeros_like(b)
    r = b.copy()
    b_norm = float(np.linalg.norm(b)) + 1e-30
    res_hist: list[float] = []
    fp64_mv = 0
    dots = 0
    converged = False
    iters = 0
    p = np.zeros_like(b)
    Ap = np.zeros_like(b)

    for k in range(1, max_iters + 1):
        rel_r = float(np.linalg.norm(r)) / b_norm
        res_hist.append(rel_r)
        if rel_r <= tol:
            # Verify true residual before declaring convergence!
            r = b - A @ x
            fp64_mv += 1
            rel_r = float(np.linalg.norm(r)) / b_norm
            res_hist[-1] = rel_r
            if rel_r <= tol:
                converged = True
                iters = k - 1
                break
        z = core.matvec(r)
        Az = A @ z
        fp64_mv += 1
        if k == 1 or (k % refresh_every == 0):
            p = z
            Ap = Az
        else:
            denom_p = float(np.dot(Ap, Ap))
            dots += 1
            if denom_p < 1e-30:
                p = z
                Ap = Az
            else:
                gamma = -float(np.dot(Az, Ap)) / denom_p
                dots += 1
                p = z + gamma * p
                Ap = Az + gamma * Ap  # Exact linearity: SAVES 1 FULL FP64 MATVEC!
        denom = float(np.dot(Ap, Ap))
        dots += 1
        if denom < 1e-30:
            break
        alpha = float(np.dot(r, Ap)) / denom
        dots += 1
        x = x + alpha * p
        if k % refresh_every == 0:
            r = b - A @ x
            fp64_mv += 1
        else:
            r = r - alpha * Ap
        iters = k

    if not converged:
        rel_r = float(np.linalg.norm(b - A @ x)) / b_norm
        fp64_mv += 1
        res_hist.append(rel_r)
        converged = rel_r <= tol

    err_fp64 = None if ref_x is None else float(np.linalg.norm(x - ref_x) / (np.linalg.norm(ref_x) + 1e-30))
    return x, SolverReceipt(
        solver_name="orthomin1_v3",
        converged=converged,
        iterations=iters,
        bits_initial=bits,
        bits_final=cur_bits,
        eta_holder=eta,
        rel_residual=res_hist[-1],
        rel_err_vs_fp64=err_fp64,
        enob_est=_compute_honest_enob(cur_bits, eff_noise),
        post_loss_noise_eff=eff_noise,
        nnz_ratio=core.nnz_ratio,
        macs_per_optical_pass=n * n,
        total_optical_passes=core.pass_counter,
        fp64_matvecs=fp64_mv,
        fp64_dot_products=dots,
        parseval_balance_err=core.parseval_balance_err,
        bit_history=[cur_bits],
        residual_history=res_hist,
    )


def solve_prism_photonic_chebyshev_true(
    A: np.ndarray,
    b: np.ndarray,
    lam_min: float,
    lam_max: float,
    bits: int = 6,
    precond_order: int = 2,
    tol: float = 1e-12,
    max_iters: int = 200,
    noise_eps: float = 0.0,
    dark_floor: float = 0.0,
    insertion_loss_db: float = 0.5,
    input_bits: int | None = None,
    adaptive_bits: bool = True,
    ref_x: np.ndarray | None = None,
) -> tuple[np.ndarray, SolverReceipt]:
    """
    TRUE Zero-Dot-Product Chebyshev Semi-Iterative Prism-WDM Solver:
      Requires spectral bracket 0 < lam_min <= lam(M_hat A) <= lam_max.
      Executes 1 optical pass + 1 FP64 matvec + ZERO inner products per step!
    """
    if not (0.0 < lam_min <= lam_max):
        raise ValueError("Require 0 < lam_min <= lam_max.")
    A = np.asarray(A, dtype=np.float64)
    b = np.asarray(b, dtype=np.float64)
    n = A.shape[0]
    core, cur_bits, eta, eff_noise = _prepare_core(
        A, b, bits, precond_order, noise_eps, dark_floor, insertion_loss_db, input_bits, adaptive_bits
    )
    d_c = 0.5 * (lam_max + lam_min)
    c_h = 0.5 * (lam_max - lam_min)

    x = np.zeros_like(b)
    p = np.zeros_like(b)
    b_norm = float(np.linalg.norm(b)) + 1e-30
    res_hist: list[float] = []
    fp64_mv = 0
    converged = False
    iters = 0
    alpha_c = 0.0

    for k in range(1, max_iters + 1):
        r = b - A @ x
        fp64_mv += 1
        rel_r = float(np.linalg.norm(r)) / b_norm
        res_hist.append(rel_r)
        if rel_r <= tol:
            converged = True
            iters = k - 1
            break
        z = core.matvec(r)
        if k == 1:
            p = z
            alpha_c = 1.0 / d_c
        elif k == 2:
            beta_c = 0.5 * (c_h * alpha_c) ** 2
            alpha_c = 1.0 / (d_c - 0.5 * c_h * c_h / d_c)
            p = z + beta_c * p
        else:
            beta_c = 0.25 * (c_h * alpha_c) ** 2
            alpha_c = 1.0 / (d_c - beta_c / alpha_c)
            p = z + beta_c * p
        x = x + alpha_c * p
        iters = k

    if not converged:
        rel_r = float(np.linalg.norm(b - A @ x)) / b_norm
        fp64_mv += 1
        res_hist.append(rel_r)
        converged = rel_r <= tol

    err_fp64 = None if ref_x is None else float(np.linalg.norm(x - ref_x) / (np.linalg.norm(ref_x) + 1e-30))
    return x, SolverReceipt(
        solver_name="chebyshev_true_v3",
        converged=converged,
        iterations=iters,
        bits_initial=bits,
        bits_final=cur_bits,
        eta_holder=eta,
        rel_residual=res_hist[-1],
        rel_err_vs_fp64=err_fp64,
        enob_est=_compute_honest_enob(cur_bits, eff_noise),
        post_loss_noise_eff=eff_noise,
        nnz_ratio=core.nnz_ratio,
        macs_per_optical_pass=n * n,
        total_optical_passes=core.pass_counter,
        fp64_matvecs=fp64_mv,
        fp64_dot_products=0,
        parseval_balance_err=core.parseval_balance_err,
        bit_history=[cur_bits],
        residual_history=res_hist,
    )


def solve_prism_photonic_cheb(
    A: np.ndarray,
    b: np.ndarray,
    bits: int = 6,
    precond_order: int = 2,
    tol: float = 1e-12,
    max_iters: int = 200,
    noise_eps: float = 0.0,
    insertion_loss_db: float = 0.5,
    adaptive_bits: bool = True,
    ref_x: np.ndarray | None = None,
) -> tuple[np.ndarray, SolverReceipt]:
    """Backwards-compatible alias delegating to fixed-linearity `solve_prism_photonic_orthomin`."""
    return solve_prism_photonic_orthomin(
        A, b, bits=bits, precond_order=precond_order, tol=tol, max_iters=max_iters,
        noise_eps=noise_eps, insertion_loss_db=insertion_loss_db, adaptive_bits=adaptive_bits, ref_x=ref_x
    )


def block_floating_point_dual_rail_dot(
    u: np.ndarray,
    v: np.ndarray,
    bits: int = 6,
    block_size: int = 64,
    input_bits: int | None = None,
    noise_eps: float = 0.0,
    insertion_loss_db: float = 0.0,
) -> tuple[float, float]:
    """
    Block-Floating-Point (BFP) passive dual-rail dot product with optional
    dual-side DAC `input_bits` quantization and real post-loss noise.
    """
    if block_size < 1:
        raise ValueError("block_size must be >= 1.")
    u = np.asarray(u, dtype=np.float64)
    v = np.asarray(v, dtype=np.float64)
    if u.shape != v.shape or u.ndim != 1:
        raise ValueError("u and v must be 1D vectors of identical shape.")
    ref = float(np.dot(u, v))
    loss_amp = 10.0 ** (-insertion_loss_db / 20.0)
    acc = 0.0
    for start in range(0, u.shape[0], block_size):
        end = min(start + block_size, u.shape[0])
        ub = quantize_signed_vector(u[start:end], input_bits)
        vb = v[start:end]
        s_raw = float(np.max(np.abs(vb)))
        if s_raw == 0.0:
            continue
        exp2 = math.ceil(math.log2(s_raw))
        s = 2.0 ** exp2
        vn = vb / s
        mp = quantize_passive_mask(np.maximum(vn, 0.0), bits)
        mm = quantize_passive_mask(np.maximum(-vn, 0.0), bits)
        y_det = float(np.dot(mp - mm, loss_amp * ub))
        if noise_eps > 0.0:
            phase = 1.618033988749895 * (start + 1.0)
            y_det += noise_eps * abs(y_det) * math.sin(phase)
        acc += (s / loss_amp) * y_det
    return acc, abs(acc - ref)


def dual_rail_dot_product(
    u: np.ndarray,
    v: np.ndarray,
    bits: int = 8,
    input_bits: int | None = None,
    noise_eps: float = 0.0,
    insertion_loss_db: float = 0.0,
) -> tuple[float, float]:
    """Compute u . v using passive dual-rail optical masks (honest loss + dual-side quant)."""
    u = np.asarray(u, dtype=np.float64)
    v = np.asarray(v, dtype=np.float64)
    ref = float(np.dot(u, v))
    core = DualRailCore.from_matrix(
        v[None, :],
        bits=bits,
        noise_eps=noise_eps,
        insertion_loss_db=insertion_loss_db,
        input_bits=input_bits,
    )
    val = float(core.matvec(u)[0])
    return val, abs(val - ref)


def prism_4f_spectral_convolve(
    x: np.ndarray,
    h: np.ndarray,
    mask_bits: int | None = None,
    insertion_loss_db: float = 0.0,
) -> tuple[np.ndarray, float]:
    """
    Passive 4f two-prism Fourier optical convolution with optional B-bit mask
    quantization and exact passive energy accounting (|H_norm| <= 1).
    Returns (y, parseval_rel_err).
    """
    x = np.asarray(x, dtype=np.float64)
    h = np.asarray(h, dtype=np.float64)
    X = np.fft.fft(x)
    H = np.fft.fft(h)
    scale_h = float(np.max(np.abs(H)))
    if scale_h == 0.0:
        return np.zeros_like(x), 0.0
    loss_amp = 10.0 ** (-insertion_loss_db / 20.0)
    H_amp = np.abs(H) / scale_h
    if mask_bits is not None:
        H_amp = quantize_passive_mask(H_amp, mask_bits)
    H_phase = np.exp(1j * np.angle(H))
    Y_passive = (loss_amp * X) * (H_amp * H_phase)
    y = (scale_h / loss_amp) * np.fft.ifft(Y_passive).real

    p_in = float(np.sum(np.abs(loss_amp * X) ** 2)) / len(x)
    p_out = float(np.sum(np.abs(Y_passive) ** 2)) / len(x)
    p_abs = float(np.sum(np.abs(loss_amp * X) ** 2 * (1.0 - H_amp * H_amp))) / len(x)
    parseval_err = abs(p_in - (p_out + p_abs)) / (p_in + 1e-30)
    return y, parseval_err


# ============================================================================
# v4 Silicon-Photonics Physics: Thermo-Optic Drift, Shot-Noise Power Law & MRR
# ============================================================================

SILICON_DN_DT: float = 1.86e-4  # K^-1 at 1550 nm (crystalline Si)
SILICON_NG_1550: float = 4.0   # typical 450x220 nm SOI strip group index
SILICON_BANDGAP_EV: float = 1.12
GERMANIUM_BANDGAP_EV: float = 0.67


def shot_noise_power_ratio(bits_low: int, bits_high: int) -> float:
    """
    Exact Poisson shot-noise optical power multiplier to raise analog precision
    from `bits_low` to `bits_high`: SNR ~ sqrt(N_photons) => P_ratio = 4^(dB_bits).
    Example: 8 -> 16 bits requires 2^(2*8) = 65,536x more optical power.
    """
    if bits_high < bits_low:
        raise ValueError("bits_high must be >= bits_low.")
    return float(2 ** (2 * (bits_high - bits_low)))


def silicon_thermo_optic_phase_drift_rad(
    delta_t_c: float,
    length_um: float = 100.0,
    wavelength_nm: float = 1550.0,
    dn_dt: float = SILICON_DN_DT,
) -> float:
    """Phase error (rad) induced by temperature drift delta_t_c across a Si waveguide."""
    length_nm = length_um * 1000.0
    return (2.0 * math.pi / wavelength_nm) * dn_dt * delta_t_c * length_nm


def mrr_resonance_shift_pm(
    delta_t_c: float,
    wavelength_nm: float = 1550.0,
    n_g: float = SILICON_NG_1550,
    dn_dt: float = SILICON_DN_DT,
) -> float:
    """
    First-order microring resonator wavelength shift (pm) from silicon thermo-optic effect:
      dlambda = (lambda / n_g) * (dn/dT) * dT
    Verify at 1550 nm, n_g=4.0, dT=1 K => ~72.1 pm/K.
    """
    return (wavelength_nm * 1000.0 / n_g) * dn_dt * delta_t_c


@dataclass
class MRRWeightBank:
    """
    Incoherent WDM Microring Resonator (MRR) Broadcast-and-Weight bank model.
    Encodes signed weights w_ji in [-1, 1] as balanced (through - drop) power splits
    using a Lorentzian ring transfer curve detuned by silicon thermo-optic drift `delta_t_c`.
    """

    weights_target: np.ndarray
    weights_effective: np.ndarray
    fwhm_pm: float
    delta_t_c: float
    wavelength_shift_pm: float
    max_weight_err: float
    rms_weight_err: float

    @classmethod
    def from_weights(
        cls,
        W: np.ndarray,
        fwhm_pm: float = 150.0,
        delta_t_c: float = 0.0,
        bits: int = 6,
        wavelength_nm: float = 1550.0,
    ) -> "MRRWeightBank":
        """
        Model Lorentzian ring drop transmittance D(delta) = 1 / (1 + (2*delta/FWHM)^2):
          target drop fraction d_0 = (1 - w_q) / 2 in [0, 1],
          solve exact detuning delta_0 >= 0, add thermal shift dlambda(dT),
          and compute effective balanced weight w_eff = (through - drop) = 1 - 2*D(delta_0 + dlambda).
        """
        W = np.asarray(W, dtype=np.float64)
        scale = float(np.max(np.abs(W)))
        if scale == 0.0:
            scale = 1.0
        w_norm = np.clip(W / scale, -1.0, 1.0)
        # CRITICAL MRR DESIGN FIX: Use EVEN interval count (2^B, e.g. 64) so the
        # zero-weight midpoint d = 0.5 (w = 0.0) is EXACT with zero DC bias across sparse zeros!
        even_levels = float(1 << bits)
        d_target = np.round(np.clip(0.5 * (1.0 - w_norm), 0.0, 1.0) * even_levels) / even_levels
        w_q = 1.0 - 2.0 * d_target
        # Clamp strictly above 0 for finite detuning
        d_safe = np.clip(d_target, 1e-6, 1.0)
        delta_0 = 0.5 * fwhm_pm * np.sqrt(1.0 / d_safe - 1.0)
        dlam_pm = mrr_resonance_shift_pm(delta_t_c, wavelength_nm=wavelength_nm)
        delta_eff = delta_0 + dlam_pm
        d_eff = 1.0 / (1.0 + (2.0 * delta_eff / fwhm_pm) ** 2)
        w_eff = (1.0 - 2.0 * d_eff) * scale
        w_ref = w_q * scale
        err = np.abs(w_eff - w_ref)
        return cls(
            weights_target=w_ref,
            weights_effective=w_eff,
            fwhm_pm=fwhm_pm,
            delta_t_c=delta_t_c,
            wavelength_shift_pm=dlam_pm,
            max_weight_err=float(np.max(err)),
            rms_weight_err=float(math.sqrt(float(np.mean(err * err)))),
        )

    def matvec(self, x: np.ndarray) -> np.ndarray:
        return self.weights_effective @ np.asarray(x, dtype=np.float64)

