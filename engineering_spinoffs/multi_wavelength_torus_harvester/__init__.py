"""Multi-Wavelength Orthogonal Torus Harvester & Strang-Feshbach Time Engine.

Author: Qamar Munawer
Affiliation: Brandenburg University of Technology Cottbus-Senftenberg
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
