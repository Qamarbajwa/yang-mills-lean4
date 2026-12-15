# Multi-Wavelength Orthogonal Torus Harvester & Strang-Feshbach Time Engine

**Author:** Qamar Munawer  
**Copyright (c) 2026 Qamar Munawer. All rights reserved.**  
**Patent Notice: Includes subject matter of associated patent application(s) by Qamar Munawer (Patent Pending; see root NOTICE).**  
**Affiliation:** Brandenburg University of Technology Cottbus-Senftenberg  
**Methodology Note:** `ai is being used as a tool`  
**Formal Companion:** `YM211`–`YM213` (`status: verified-finite`)

## Overview

In conventional planar infrared or terahertz P-N wafers, photon absorption (`mu`) and minority-carrier diffusion (`L_d`) share the **same collinear thickness axis** `d`. Whenever `mu * L_d << 1`, planar quantum efficiency is strictly trapped below `mu * L_d` (`YM212` Theorem 2a).

This engineering spinoff decouples the two axes on a **micro-ring torus waveguide (`R > r > 0`)**:
1. **Orthogonal Spatial Decoupling (`YM211` & `YM212`):** Long-wavelength photons circulate `N` toroidal laps along `2 * pi * R * N` until absorbed, while photogenerated carriers extract across the ultra-thin orthogonal minor radius `r << L_d`.
2. **Critical Time-Rate Matching (`YM213`):** Temporal coupled-mode efficiency `4 * gamma_c * gamma_a / (gamma_c + gamma_a)^2` reaches **100% reflectionless coupling** if and only if ring capture lifetime `tau_c` equals carrier extraction time `tau_a`.
3. **Symmetric Strang-Trotter Time-Stepping (`YM213`):** Wrapping half-electric steps around magnetic updates `(1 - tau*A/2)(1 - tau*B)(1 - tau*A/2)` eliminates non-Hermitian `[A, B]` skew drift identically at every time step `tau`.
4. **Thermodynamic Compliance (`YM212`):** All models strictly obey First-Law energy conservation (`0 <= eta < 1`) and Carnot's Second Law (`eta_thermal <= 1 - T_c / T_h`).

## Run Verification

```powershell
python engineering_spinoffs/multi_wavelength_torus_harvester/test_torus_harvester_and_time_engine.py
```
