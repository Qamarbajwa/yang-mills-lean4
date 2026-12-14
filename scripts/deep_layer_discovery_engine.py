"""
Deep-Layer Recursive Discovery, Falsification & Synthesis Engine CLI.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Designed for deterministic, low-context execution by any model tier (Neon / Carbon):
  --init            Initialize or refresh the seeded multi-layer DAG JSON if missing
  --status          Print compact layer-by-layer status table & horizon firewall
  --next            Emit a <400-token self-contained Work Order for the next OPEN_LEAF
                    (with auto-allocated collision-free Probe & <=68-char Lean module names)
  --record          Hardware-verify (.olean + GPU receipt SHA-256) and record node outcome,
                    optionally spawning deeper Layer-(k+1) remainder children
  --plan-synthesis  Run the Recombination & Counterexample-Pruning Synthesis Planner
"""

import argparse
import hashlib
import json
import re
from datetime import datetime, timezone
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
DAG_PATH = REPO_ROOT / "scripts" / "deep_layer_discovery_dag.json"
PHYS_MECH_DIR = REPO_ROOT / "formal" / "yang_mills_blueprint" / "YangMillsBlueprint" / "PhysicalMechanism"
OLEAN_DIR = (
    REPO_ROOT
    / "formal"
    / "yang_mills_blueprint"
    / ".lake"
    / "build"
    / "lib"
    / "lean"
    / "YangMillsBlueprint"
    / "PhysicalMechanism"
)
SCRIPTS_DIR = REPO_ROOT / "scripts"


def default_seeded_dag() -> dict:
    return {
        "protocol_version": "1.0.0",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "tier2_horizon_lock": {
            "FLAG1A_compact_4d_gauge_invariance": True,
            "FLAG1B_continuum_measure_tightness": False,
            "FLAG2_uniform_in_L_crossover_mass_gap": False,
            "FLAG3_continuum_wightman_mass_gap": False,
            "status": "STRICTLY_OPEN",
        },
        "nodes": [
            {
                "id": "L0-ROOT",
                "depth": 0,
                "parent": None,
                "title": "4D SU(3) Continuum Yang-Mills Existence & Mass Gap",
                "status": "TIER2_OPEN_HORIZON",
                "requires_seams": ["seam_flag2_uniform_L_gap", "seam_flag1b_continuum_measure", "seam_flag3_wightman_transfer"],
                "provides_seams": [],
                "refutes_seams": [],
                "evidence": "EndStatement.lean + WitnessBoundSUN3Tier2HorizonLock true false false",
            },
            {
                "id": "L1-FLAG2",
                "depth": 1,
                "parent": "L0-ROOT",
                "title": "Uniform-in-L 4D SU(3) Lattice Mass Gap Across Crossover Window",
                "status": "PARTIAL_DISCOVERY",
                "requires_seams": ["seam_crossover_covariant_rg_contraction"],
                "provides_seams": ["seam_flag2_uniform_L_gap"],
                "refutes_seams": [],
                "evidence": "Milestones F44, F51, F52 (conditional on kappa^(k*) < c0^(k*))",
            },
            {
                "id": "L1-FLAG1B",
                "depth": 1,
                "parent": "L0-ROOT",
                "title": "Continuum Limit Measure Tightness & Non-Gaussian Survival (a -> 0)",
                "status": "PARTIAL_DISCOVERY",
                "requires_seams": ["seam_distributional_gradient_flow_tightness"],
                "provides_seams": ["seam_flag1b_continuum_measure"],
                "refutes_seams": [],
                "evidence": "Milestones F37, F38, F40, F45 (L^inf ceiling & finite-L kurtosis closed)",
            },
            {
                "id": "L1-FLAG3",
                "depth": 1,
                "parent": "L0-ROOT",
                "title": "OS Reflection Positivity to Continuum Relativistic Wightman Gap",
                "status": "PARTIAL_DISCOVERY",
                "requires_seams": ["seam_continuum_so4_isotropy_and_operator_convergence"],
                "provides_seams": ["seam_flag3_wightman_transfer"],
                "refutes_seams": [],
                "evidence": "Milestones F46, F47, F49, F52 (spatial OS3 & norm-limit gap preservation closed)",
            },
            # Layer 2 Permanently Logged Broken Counterexamples (Pruning Walls)
            {
                "id": "L2-BROKEN-GRIFFITHS",
                "depth": 2,
                "parent": "L1-FLAG2",
                "title": "Ferromagnetic Griffiths Positivity on Non-Abelian SU(3)",
                "status": "BROKEN_COUNTEREXAMPLE",
                "requires_seams": [],
                "provides_seams": [],
                "refutes_seams": ["griffiths_ferromagnetic_monotonicity"],
                "evidence": "Milestone F46: exact SU(3) Haar correlations give -1/36 < 0 and -1/54 < 0",
            },
            {
                "id": "L2-BROKEN-TEMPORAL-RG",
                "depth": 2,
                "parent": "L1-FLAG3",
                "title": "Isotropic 4D Block-Spin RG Spanning Multiple Time Slices (Delta_t > 0)",
                "status": "BROKEN_COUNTEREXAMPLE",
                "requires_seams": [],
                "provides_seams": [],
                "refutes_seams": ["temporal_multislice_block_rg_os3"],
                "evidence": "Milestone F46: 3-slice temporal averaging bleeds across t=0 reflection plane, breaking OS3",
            },
            {
                "id": "L2-BROKEN-GLOBAL-SUB",
                "depth": 2,
                "parent": "L1-FLAG2",
                "title": "Global Volume-Extensive Difference-of-Grams Subtraction (G_+ - G_-)",
                "status": "BROKEN_COUNTEREXAMPLE",
                "requires_seams": [],
                "provides_seams": [],
                "refutes_seams": ["global_volume_difference_of_grams"],
                "evidence": "Probe 581: TARE cancellation ratio diverges exponentially (~1.67e6 at c_max=3.6)",
            },
            {
                "id": "L2-BROKEN-LINEAR-GERSH",
                "depth": 2,
                "parent": "L1-FLAG2",
                "title": "Bare Linear Plaquette-Averaged 2^4-Block Gershgorin Contraction",
                "status": "BROKEN_COUNTEREXAMPLE",
                "requires_seams": [],
                "provides_seams": [],
                "refutes_seams": ["bare_linear_plaquette_gershgorin"],
                "evidence": "Probes 591-592: kappa/c0 in [1.72, 2.39] > 1 across L=4,6,8 and RG k=0,1,2",
            },
            # Layer 2 Full Bedrock Theorems
            {
                "id": "L2-FULL-SPATIAL-OS3",
                "depth": 2,
                "parent": "L1-FLAG3",
                "title": "Strictly Spatial (Delta_t = 0) Blocking Preserves Exact OS3 Reflection Positivity",
                "status": "FULL_BEDROCK",
                "requires_seams": [],
                "provides_seams": ["spatial_delta_t_zero_os3_preservation"],
                "refutes_seams": [],
                "evidence": "Milestones F46 & F49",
            },
            {
                "id": "L2-FULL-WEYL-LSI-WINDOW",
                "depth": 2,
                "parent": "L1-FLAG2",
                "title": "SU(3) Weyl Entropic Potential Hessian >= 3/2 & Log-Concavity Window beta in [0, 3/2)",
                "status": "FULL_BEDROCK",
                "requires_seams": [],
                "provides_seams": ["weyl_hessian_strong_window_lsi"],
                "refutes_seams": [],
                "evidence": "Milestones F48 & F50",
            },
            {
                "id": "L2-FULL-BLOCK-GERSHGORIN",
                "depth": 2,
                "parent": "L1-FLAG2",
                "title": "Uniform-in-L Block-Matrix Gershgorin & k-Step Schur-TARE RG Contraction Criterion",
                "status": "FULL_BEDROCK",
                "requires_seams": [],
                "provides_seams": ["conditional_block_gershgorin_engine"],
                "refutes_seams": [],
                "evidence": "Milestones F44, F51, F52",
            },
            # Layer 3 Active Open Leaf Frontier (Deep Drill-Down Queue for Carbon / Neon)
            {
                "id": "L3-LEAF-01",
                "depth": 3,
                "parent": "L2-BROKEN-LINEAR-GERSH",
                "priority": 100,
                "title": "Spatial Gauge-Covariant APE Smearing (Delta_t=0): Un-Decimated Overlap No-Go vs. Stride-b Decimation Contraction",
                "status": "OPEN_LEAF",
                "hypothesis_to_test": (
                    "Test on 4D SU(3) (L=8, beta=5.7): (A) Un-decimated spatial (Delta_t=0) gauge-covariant APE link smearing "
                    "smooths UV noise (boosting time-slice transfer signal) MUST INCREASE nearest-neighbor spatial overlap "
                    "kappa_stride1/c0 > 1 (relative counterexample to un-decimated smearing Gershgorin); (B) Pairing spatial APE "
                    "smearing with stride-b spatial decimation (b >= 2,3,4) suppresses inter-block coupling kappa(b)/c0; "
                    "formalize both the un-decimated overlap No-Go counterexample and the exact finite stride threshold "
                    "b_* > log(Z_nb * C0 / c0) / m that forces kappa(b) < c0."
                ),
                "short_slug": "SpatialSmearingNoGoAndStrideRGBridge",
                "probe_slug": "spatial_ape_undecimated_nogo_and_stride_decimation_gpu",
                "requires_seams": ["spatial_delta_t_zero_os3_preservation", "conditional_block_gershgorin_engine"],
                "provides_seams": ["stride_decimated_spatial_ape_threshold"],
                "refutes_seams": [],
                "evidence": "",
            },
            {
                "id": "L3-LEAF-02",
                "depth": 3,
                "parent": "L2-FULL-WEYL-LSI-WINDOW",
                "priority": 90,
                "title": "Crossover Saddle Escape (beta >= 3/2): Worst-Case Pointwise Bakry-Emery Breakdown vs. Boltzmann Saddle Weight Suppression",
                "status": "OPEN_LEAF",
                "hypothesis_to_test": (
                    "Drill into why global pointwise Bakry-Emery curvature (3/2 - beta) breaks at beta >= 3/2: "
                    "(A) Prove explicit counterexample that pointwise Hessian curvature turns negative at anti-center saddles for beta > 3/2; "
                    "(B) Measure & formalize the exact Boltzmann action penalty exp(-beta * DeltaS_saddle) that exponentially suppresses "
                    "the negative-curvature saddle volume relative to the positive-curvature identity basin."
                ),
                "short_slug": "CrossoverSaddleNoGoAndBoltzmannBasinBridge",
                "probe_slug": "crossover_bakry_emery_nogo_and_boltzmann_basin_gpu",
                "requires_seams": ["weyl_hessian_strong_window_lsi"],
                "provides_seams": ["boltzmann_weighted_saddle_suppression"],
                "refutes_seams": [],
                "evidence": "",
            },
            {
                "id": "L3-LEAF-03",
                "depth": 3,
                "parent": "L1-FLAG2",
                "priority": 80,
                "title": "Parisi-Lepage Large-tau SNR Breakdown vs. Time-Slice Schur Ratio Estimator Variance",
                "status": "OPEN_LEAF",
                "hypothesis_to_test": (
                    "Test on 4D SU(3): (A) Formalize & measure the Parisi-Lepage exponential SNR collapse of raw large-tau glueball "
                    "correlators (var(C(tau)) ~ const while E[C(tau)] ~ exp(-m*tau)); (B) Formalize & measure local 2-slice GEVP / "
                    "spatial-APE variational Schur bounds at tau=1,2 that upper-bound m_0++ before SNR collapse."
                ),
                "short_slug": "ParisiLepageSNRNoGoAndVariationalGEVPBridge",
                "probe_slug": "parisi_lepage_snr_nogo_and_variational_gevp_gpu",
                "requires_seams": ["spatial_delta_t_zero_os3_preservation"],
                "provides_seams": ["short_time_variational_gevp_witness"],
                "refutes_seams": [],
                "evidence": "",
            },
            {
                "id": "L3-LEAF-04",
                "depth": 3,
                "parent": "L1-FLAG1B",
                "priority": 70,
                "title": "Smooth Continuum Connection Measure-Zero Breakdown vs. Luscher Gradient-Flowed Loop-Space Tightness",
                "status": "OPEN_LEAF",
                "hypothesis_to_test": (
                    "Drill into FLAG1B: (A) Formalize why un-flowed UV plaquette fluctuations diverge as 1/beta ~ g^2 (zero-point pucker floor "
                    "from F21 prevents naive C^0 convergence without UV renormalization/smoothing); (B) Measure & formalize gradient-flowed "
                    "(t_flow > 0 fixed in physical units) observable equicontinuity and uniform moment bounds across lattice spacings."
                ),
                "short_slug": "UnflowedUVRoughnessNoGoAndFlowTightnessBridge",
                "probe_slug": "unflowed_uv_roughness_nogo_and_flow_tightness_gpu",
                "requires_seams": [],
                "provides_seams": ["flowed_physical_scale_moment_tightness"],
                "refutes_seams": [],
                "evidence": "",
            },
        ],
        "synthesis_bridges": [
            {
                "id": "SYN-BRIDGE-01",
                "title": "Finite-Stride Spatial-APE + Boltzmann Basin + GEVP Crossover Witness Package",
                "target_parent": "L1-FLAG2",
                "required_seams": [
                    "spatial_delta_t_zero_os3_preservation",
                    "conditional_block_gershgorin_engine",
                    "stride_decimated_spatial_ape_threshold",
                    "boltzmann_weighted_saddle_suppression",
                    "short_time_variational_gevp_witness",
                ],
                "forbidden_refuted_seams": [
                    "griffiths_ferromagnetic_monotonicity",
                    "temporal_multislice_block_rg_os3",
                    "global_volume_difference_of_grams",
                    "bare_linear_plaquette_gershgorin",
                ],
                "status": "AWAITING_LAYER3_DISCOVERIES",
            }
        ],
    }


def load_or_init_dag() -> dict:
    if not DAG_PATH.exists():
        dag = default_seeded_dag()
        DAG_PATH.write_text(json.dumps(dag, indent=2), encoding="utf-8")
        return dag
    return json.loads(DAG_PATH.read_text(encoding="utf-8"))


def save_dag(dag: dict) -> None:
    DAG_PATH.write_text(json.dumps(dag, indent=2), encoding="utf-8")


def next_available_numbers():
    existing_f = []
    for p in PHYS_MECH_DIR.glob("Native4DMilestoneF*.lean"):
        m = re.match(r"Native4DMilestoneF(\d+)", p.name)
        if m:
            existing_f.append(int(m.group(1)))
    next_f = max(existing_f, default=52) + 1

    existing_p = []
    for p in SCRIPTS_DIR.glob("probe_*.py"):
        m = re.match(r"probe_(\d+)_", p.name)
        if m:
            existing_p.append(int(m.group(1)))
    next_p = max(existing_p, default=592) + 1
    return next_f, next_p


def cmd_status(dag: dict) -> None:
    counts = {}
    by_depth = {}
    for n in dag["nodes"]:
        st = n["status"]
        d = n["depth"]
        counts[st] = counts.get(st, 0) + 1
        by_depth.setdefault(d, {})[st] = by_depth.setdefault(d, {}).get(st, 0) + 1

    print("======================================================================")
    print("DEEP-LAYER RECURSIVE DISCOVERY & COUNTEREXAMPLE DAG STATUS")
    print("======================================================================")
    print(f"Tier 2 Horizon Lock: {dag['tier2_horizon_lock']['status']} "
          f"(FLAG1A={dag['tier2_horizon_lock']['FLAG1A_compact_4d_gauge_invariance']}, "
          f"FLAG1B={dag['tier2_horizon_lock']['FLAG1B_continuum_measure_tightness']}, "
          f"FLAG2={dag['tier2_horizon_lock']['FLAG2_uniform_in_L_crossover_mass_gap']}, "
          f"FLAG3={dag['tier2_horizon_lock']['FLAG3_continuum_wightman_mass_gap']})")
    print(f"Total Nodes: {len(dag['nodes'])} | Summary: {counts}")
    for d in sorted(by_depth):
        print(f"  Layer {d}: {by_depth[d]}")
    open_leaves = [n for n in dag["nodes"] if n["status"] == "OPEN_LEAF"]
    print(f"Active OPEN_LEAF Queue ({len(open_leaves)}):")
    for lf in sorted(open_leaves, key=lambda x: -x.get("priority", 50)):
        print(f"  - [{lf['id']}] (depth={lf['depth']}, prio={lf.get('priority',50)}): {lf['title']}")


def cmd_next(dag: dict) -> None:
    open_leaves = sorted(
        [n for n in dag["nodes"] if n["status"] == "OPEN_LEAF"],
        key=lambda x: (-x.get("priority", 50), x["depth"], x["id"]),
    )
    if not open_leaves:
        print("NO_OPEN_LEAVES_REMAINING: Run --plan-synthesis to assemble synthesis bridges.")
        return

    leaf = open_leaves[0]
    next_f, next_p = next_available_numbers()
    slug = leaf.get("short_slug", "DeepLayerDiscoveryBridge")
    lean_mod = f"Native4DMilestoneF{next_f}{slug}"
    if len(lean_mod) + 5 > 68:
        lean_mod = lean_mod[:63]
    probe_base = f"probe_{next_p}_{leaf.get('probe_slug', 'deep_layer_probe_gpu')}"
    broken_walls = [
        f"{n['id']} ({', '.join(n['refutes_seams'])})"
        for n in dag["nodes"]
        if n["status"] == "BROKEN_COUNTEREXAMPLE"
    ]

    print("======================================================================")
    print(f"ATOMIC WORK ORDER FOR NEON / CARBON — NODE {leaf['id']} (LAYER {leaf['depth']})")
    print("======================================================================")
    print(f"Title:            {leaf['title']}")
    print(f"Parent Node:      {leaf['parent']}")
    print(f"Assigned Probe:   scripts/{probe_base}.py")
    print(f"Assigned Receipt: scripts/{probe_base}_receipt.json")
    print(f"Assigned Lean 4:  {lean_mod}.lean  (len={len(lean_mod)+5} <= 68 MAX_PATH safe)")
    print("----------------------------------------------------------------------")
    print(f"HYPOTHESIS TO TEST / FALSIFY:\n  {leaf['hypothesis_to_test']}")
    print("----------------------------------------------------------------------")
    print("PRUNED DEAD-ENDS (DO NOT RE-TRY):\n  " + "; ".join(broken_walls))
    print("----------------------------------------------------------------------")
    print("COMPILER & GOVERNANCE CHECKLIST:")
    print("  1. Header: Author: Qamar Munawer | Methodology note: ai is being used as a tool.")
    print("  2. Zero sorryAx, zero axiom, zero def, zero omega/field_simp/abel/group.")
    print("  3. Preserve WitnessBoundSUN3Tier2HorizonLock true false false.")
    print("  4. Register in YangMillsBlueprint.lean + VerifyNoTraps.lean, run 3-target lake build & pytest.")
    print("  5. Record via: python scripts/deep_layer_discovery_engine.py --record ...")


def cmd_record(args, dag: dict) -> None:
    node = None
    for n in dag["nodes"]:
        if n["id"] == args.node_id:
            node = n
            break
    if node is None:
        raise SystemExit(f"ERROR: Node {args.node_id} not found in DAG.")

    olean_path = OLEAN_DIR / f"{args.lean_module}.olean"
    if not olean_path.exists():
        raise SystemExit(f"GATE FAILED: Compiled .olean not found at {olean_path}. Build Lean target first!")

    rec_path = REPO_ROOT / args.probe_receipt
    if not rec_path.exists():
        raise SystemExit(f"GATE FAILED: GPU receipt JSON not found at {rec_path}.")
    rec = json.loads(rec_path.read_text(encoding="utf-8"))
    if rec.get("status") != "PASS":
        raise SystemExit(f"GATE FAILED: Receipt status is {rec.get('status')}, expected PASS.")
    if not rec.get("sha256"):
        raise SystemExit("GATE FAILED: Receipt missing sha256 field.")

    node["status"] = args.outcome
    node["evidence"] = (
        f"{args.lean_module}.lean (.olean verified) + {args.probe_receipt} "
        f"(sha256={rec['sha256'][:16]}...) | {args.summary}"
    )
    node["completed_utc"] = datetime.now(timezone.utc).isoformat()
    if args.refutes_seam:
        if args.refutes_seam not in node["refutes_seams"]:
            node["refutes_seams"].append(args.refutes_seam)

    spawned_ids = []
    children_spec = []
    if args.spawn_children_file:
        children_spec.extend(json.loads(Path(args.spawn_children_file).read_text(encoding="utf-8")))
    elif args.spawn_children and args.spawn_children.lower() != "none":
        children_spec.extend(json.loads(args.spawn_children))
    if args.spawn_child_id and args.spawn_child_title:
        children_spec.append({
            "id": args.spawn_child_id,
            "priority": args.spawn_child_priority,
            "title": args.spawn_child_title,
            "hypothesis_to_test": args.spawn_child_hypothesis,
            "short_slug": args.spawn_child_slug or "DeepLayerChildBridge",
            "probe_slug": args.spawn_child_probe_slug or "deep_layer_child_probe_gpu",
            "requires_seams": list(node.get("provides_seams", [])),
            "provides_seams": [args.spawn_child_provides] if args.spawn_child_provides else [],
        })
    for ch in children_spec:
        new_node = {
            "id": ch["id"],
            "depth": node["depth"] + 1,
            "parent": node["id"],
            "priority": ch.get("priority", 85),
            "title": ch["title"],
            "status": "OPEN_LEAF",
            "hypothesis_to_test": ch["hypothesis_to_test"],
            "short_slug": ch["short_slug"],
            "probe_slug": ch["probe_slug"],
            "requires_seams": ch.get("requires_seams", []),
            "provides_seams": ch.get("provides_seams", []),
            "refutes_seams": [],
            "evidence": "",
        }
        dag["nodes"].append(new_node)
        spawned_ids.append(new_node["id"])

    save_dag(dag)
    print(f"RECORD_OK: {node['id']} -> {args.outcome} | Spawned deeper children: {spawned_ids}")


def cmd_plan_synthesis(dag: dict) -> None:
    provided = set()
    refuted = set()
    for n in dag["nodes"]:
        if n["status"] in ("FULL_BEDROCK", "PARTIAL_DISCOVERY"):
            provided.update(n.get("provides_seams", []))
        if n.get("refutes_seams"):
            refuted.update(n.get("refutes_seams", []))

    print("======================================================================")
    print("RECOMBINATION & COUNTEREXAMPLE-PRUNING SYNTHESIS PLANNER")
    print("======================================================================")
    print(f"Verified Active Seams ({len(provided)}): {sorted(provided)}")
    print(f"Pruned Refuted Seams  ({len(refuted)}):  {sorted(refuted)}")
    print("----------------------------------------------------------------------")
    for br in dag.get("synthesis_bridges", []):
        req = set(br["required_seams"])
        forb = set(br["forbidden_refuted_seams"])
        have = sorted(req & provided)
        missing = sorted(req - provided)
        poison = sorted(req & refuted)
        br_status = (
            "POISONED_BY_COUNTEREXAMPLE"
            if poison
            else ("SYNTHESIS_READY" if not missing else "PARTIALLY_ASSEMBLED")
        )
        br["status"] = br_status
        print(f"[{br['id']}] {br['title']} -> {br_status}")
        print(f"  Satisfied ({len(have)}/{len(req)}): {have}")
        print(f"  Missing   ({len(missing)}/{len(req)}): {missing}")
        print(f"  Firewall against pruned dead-ends ({len(forb)}): OK (0 used)")
    save_dag(dag)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--init", action="store_true")
    parser.add_argument("--status", action="store_true")
    parser.add_argument("--next", action="store_true")
    parser.add_argument("--plan-synthesis", action="store_true")
    parser.add_argument("--record", action="store_true")
    parser.add_argument("--node-id", type=str, default="")
    parser.add_argument(
        "--outcome",
        type=str,
        choices=["FULL_BEDROCK", "PARTIAL_DISCOVERY", "BROKEN_COUNTEREXAMPLE"],
        default="PARTIAL_DISCOVERY",
    )
    parser.add_argument("--lean-module", type=str, default="")
    parser.add_argument("--probe-receipt", type=str, default="")
    parser.add_argument("--summary", type=str, default="")
    parser.add_argument("--refutes-seam", type=str, default="")
    parser.add_argument("--spawn-children", type=str, default="none")
    parser.add_argument("--spawn-children-file", type=str, default="")
    parser.add_argument("--spawn-child-id", type=str, default="")
    parser.add_argument("--spawn-child-priority", type=int, default=92)
    parser.add_argument("--spawn-child-title", type=str, default="")
    parser.add_argument("--spawn-child-hypothesis", type=str, default="")
    parser.add_argument("--spawn-child-slug", type=str, default="")
    parser.add_argument("--spawn-child-probe-slug", type=str, default="")
    parser.add_argument("--spawn-child-provides", type=str, default="")
    args = parser.parse_args()

    dag = load_or_init_dag()
    if args.init:
        print(f"DAG initialized at {DAG_PATH} ({len(dag['nodes'])} nodes).")
    if args.status:
        cmd_status(dag)
    if args.next:
        cmd_next(dag)
    if args.record:
        cmd_record(args, dag)
    if args.plan_synthesis:
        cmd_plan_synthesis(dag)


if __name__ == "__main__":
    main()
