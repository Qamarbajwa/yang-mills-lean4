"""Multi-Wavelength Orthogonal Torus Harvester & Strang-Feshbach Time Engine.

Copyright (c) 2026 Qamar Munawer. All rights reserved.
Patent Notice: Includes subject matter of associated patent application(s) by Qamar Munawer (Patent Pending; see root NOTICE).
Author: Qamar Munawer
Methodology Note: ai is being used as a tool
Epistemic & Thermodynamic Scope: status: verified-finite | open_horizon_lock: STRICTLY OPEN
Strictly obeys First-Law energy conservation (0 <= eta <= 1) and Carnot's Second Law.
"""

from .torus_harvester_and_time_engine import (
    TorusHarvesterConfig,
    evaluate_planar_vs_torus_harvester,
    evaluate_strang_vs_lie_trotter_su3,
    evaluate_tandem_and_rectenna,
)

__all__ = [
    "TorusHarvesterConfig",
    "evaluate_planar_vs_torus_harvester",
    "evaluate_strang_vs_lie_trotter_su3",
    "evaluate_tandem_and_rectenna",
]
