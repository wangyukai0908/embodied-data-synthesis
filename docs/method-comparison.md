# Unified comparison of embodied data synthesis methods

This table is the Part 3 cross-method source for the presentation. Every row answers the same questions: what is the input, what is generated, where does action supervision come from, can it enter a VLA directly, which bottleneck it addresses, and which risk to accept first.

> **Reading boundary**: “Directly trainable for VLA” only means the output has the action fields needed by a training interface, or will have them after an explicit retargeting / pseudo-label step. It does **not** mean the trained policy already improved. Engineering evidence in this repository covers DreamGen → IDM → LeRobot → GR00T and the Bridge `test/13` action-conditioned video interface only — not end-to-end WAM training.

## Unified comparison matrix

| Method | Input | Generated object | Action supervision source | Directly trainable for VLA | Main problem addressed | Primary risk / acceptance |
|---|---|---|---|---|---|---|
| Simulation / expert rollout | Scene, robot, task scripts, controller or planner | Full trajectories with synced vision, state, action, time | Simulator state, expert policy, or planner | Yes (after export to target schema) | Scale, structured actions, hazardous/rare scenes | sim2real, contact and sensor gaps; check executability, collision rate, real-robot transfer |
| MimicGen / demonstration recombination | One or more demos, object-relative poses, new scenes | Retargeted and replayed full trajectories | Original demo actions via geometric retargeting and replay | Yes (after replay filtering) | Task composition and scene variation | Replay failure, collisions; composition space limited by skill primitives |
| Human / internet video | RGB / multi-view video, task semantics | Pose/contact candidates and robot-retargeted trajectories | Pose estimation, optimization, controller replay | Conditional | Long-tail task and environment coverage | Human/robot control spaces not equivalent; occlusion and depth ambiguity; check reachability, contact, task outcome |
| Action-free video world model (DreamGen) | First frame, task text, initial scene | Future visual video | No actions initially; later IDM-style pseudo-labels | No (video alone is not trainable) | Visual variation, long-tail environments, observation coverage | Pseudo-action quality, physical consistency, long-horizon drift; check action–vision consistency |
| IDM / latent action recovery | Multi-timestep video, embodiment conditions | Fixed-length action chunks and written-back episodes | Pseudo-labels inferred by an inverse-dynamics model | Conditional (pseudo-actions need quality gates) | Restore action supervision for action-free video | Error accumulation; action-range / field mismatch; check denormalization, smoothness, state consistency |
| Action-conditioned world model (Cosmos Predict2) | First frame, real or planned action sequence | Future video that follows action conditions | External real trajectories, planner, or policy actions | Conditional (must keep external actions and other fields) | Action–vision alignment, visual augmentation | Video may not be physically consistent; check action following, contact, object motion, timing |
| WAM (FastWAM / LingBot-VA / Mimic-Video) | Current vision / world features, language, state, embodiment tags | Direct action prediction or action decoding | Structured actions in training trajectories | Yes (after full interface alignment) | Use world representations for policy action prediction | Feature layer, input window, action dim, and embodiment schema mismatch; no end-to-end evidence in this casebook yet |

## Unified explanation template

For each method, explain in this order so project-name lists do not replace the actual design:

1. **Input**: Are observations, task, robot, and control conditions complete?
2. **Generated object**: Video, candidate trajectories, pseudo-actions, or a full five-contract episode?
3. **Model / mechanism**: What do the simulator, retargeter, world model, IDM, or action head each own?
4. **Supervision source**: Sensor / planner / demo replay, or model pseudo-labels?
5. **Bottleneck**: Scale, visual coverage, task long-tail, or action supervision?
6. **Acceptance**: File decode, temporal alignment, legal actions, executability, and downstream rollout?

## Evidence and usage boundaries

- Method taxonomy and order: [`presentation-source.md`](presentation-source.md) Part 3, slides 14–26.
- DreamGen action source: [`manifests/claim-status.md`](../manifests/claim-status.md) S1–S4; actions in `.data_idm` are IDM pseudo-labels.
- Cosmos action-conditioned action source: same list S7, plus [`evidence/flowcharts/page29_action_conditioned_bridge/bridge_01_action_conditioned_overview.mmd`](../evidence/flowcharts/page29_action_conditioned_bridge/bridge_01_action_conditioned_overview.mmd); Bridge `test/13` is one interface smoke sample.
- WAM: this casebook only keeps reference architecture and interface checks; claim S9 is explicitly unverified and must not be written as completed end-to-end training.

## Recommended slide usage

Split the full table across two slides for readability:

- **Methods slide**: simulation / MimicGen, human video, action-free world models, action-conditioned world models.
- **Supervision and interfaces slide**: action-supervision sources, VLA readiness, IDM vs WAM direction differences, and primary acceptance checks.

That keeps the shared comparison axes without crushing long text onto one page.
