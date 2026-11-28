# Embodied data synthesis — presentation source (cleaned)

> Migrated from the v2 PPT editing manuscript. This is the canonical content source: the 40-slide baseline plus four approved explanatory insertions (44 slides after final renumbering).
> Final PowerPoint binary is **not** committed; see `manifests/source-of-truth.md`.

# Embodied AI Data Synthesis Methods

> PPT content source: from data contracts and method taxonomy to engineering validation

> **Insert note**: To keep existing page references stable, newly added pages in this round use an `A` suffix for now (e.g. `Slide 11A`). When generating the final PPT, renumber in insertion order; the narrative order of the four Parts is unchanged.

## How to use this document

This is an editing manuscript for PPT generation, not a continuous paper. Each `Slide` maps to one PPT page; each page keeps a single claim and lists key points, page type, and asset slots. The four Parts are the top-level structure of the briefing; when generating the PPT, lay out pages in Part order.

### Layout principles borrowed from the reference PPT (not slide content)

- Problem first, then architecture, then process, then results.
- One page answers one question; the title states the conclusion directly.
- Figures explain objects: prefer real robot photos, data samples, architecture diagrams, flowcharts, and result tables.
- When a technical term first appears, also say what it does in the pipeline.
- On result pages, write both “what this proves / what this does not prove.”

## Overall through-line

> Embodied AI data synthesis is not simply increasing video count. It centers on five data contracts—vision, state, language, action, and time—to close gaps in real-data coverage, supervision, and cost, and is ultimately accepted by downstream VLA/WAM control performance.

## Four Parts

| Part | Theme | Pages |
|---|---|---|
| Part 1 | Why embodied AI data synthesis is needed, and where it sits in the industry chain | 3–7 |
| Part 2 | What a trainable embodied trajectory consists of | 8–13 |
| Part 3 | Four main method families, action-supervision sources, and unified evaluation | 14–27 |
| Part 4 | Engineering validation and boundaries for DreamGen, GR00T, and Cosmos | 28–44 |

---

## Slide 01｜Cover

**Page type**: Cover

**Title**: Embodied AI Data Synthesis Methods

**Subtitle**: From data contracts and method taxonomy to engineering validation

**Design requirements**: White-background template; keep the title concise; do not put method details here.

---

## Slide 02｜Briefing navigation

**Page type**: Table of contents

**Title**: Four questions to answer

**Four Parts**:

1. Why data synthesis is needed, and where it sits in the industry chain
2. What a trainable embodied trajectory contains
3. How each method family produces action supervision, and how to evaluate it
4. What engineering validation has run end-to-end

**Page claim**: Define the problem and the data first, then compare methods, and finally return to engineering evidence.

**Suggested figure**: Leave space on the right for a minimal “problem → data → methods → measured results” path, with four words and matching icons.

---

# Part 1: Why embodied AI data synthesis is needed

## Slide 03｜Part 1 section page

**Page type**: Section opener

**Title**: Why embodied AI data synthesis is needed

**Subtitle**: Definition, real-data bottlenecks, and position in the industry chain

**Page role**: First pose Part 1’s three questions—“what to synthesize, why it is needed, and where it sits in the industry chain”—then move into definition and comparison.

---

## Slide 04｜Definition and core boundaries

**Page type**: Central conclusion + two boundaries

**Title**: What we synthesize is not video, but trajectories a robot can learn from

**Claim**: Around the five contracts—vision, state, language, action, and time—fill in task, scene, and embodiment distributions that real data struggles to cover.

**Two boundaries**:

- Visually watchable ≠ action-learnable
- Data source ≠ action-supervision source

**Presenter note**: Embodied data synthesis generates a temporal interaction process, not ordinary image augmentation.

**Suggested figure**: On the left, a “single video clip” schematic; on the right, a full trajectory schematic of “vision + state + language + action + time”; connect them in the middle with “not equal to.”

---

## Slide 05｜Real data vs synthetic data

**Page type**: Left–right comparison

**Title**: Real data is most trustworthy; synthetic data supplies scale and long-tail coverage

**Real data**:

- Physics and control distributions are trustworthy
- Collection, annotation, and reproduction costs are high
- Hazardous, rare, and long-tail scenes are under-covered

**Synthetic data**:

- Controllably produces scale and variation
- Can target task and environment combinations
- Must pass action-consistency and downstream quality gates

**Page conclusion**: Synthetic data complements real data; it does not replace it.

**Sources**: Open X-Embodiment, MimicGen, Cosmos Predict2.

**Suggested figure**: Left and right, one real-robot collection photo and one simulation/generation scene; label “trustworthiness, scale, long-tail” underneath.

---

## Slide 06｜Position in the industry chain

**Page type**: Horizontal flowchart

**Title**: Data synthesis sits mid-pipeline, but must return to the real robot

**Flow**:

```text
Robot / simulator
  → Collection and teleoperation
  → Cleaning / formatting
  → Data synthesis and expansion
  → VLA / world-model training
  → Simulation and real-robot validation
```

**Page conclusion**: Data synthesis is not a one-shot middle step; deployment failures feed new collection and synthesis requirements back upstream.

**Sources**: Local research survey.

**Suggested figure**: Prefer a robot training loop of “Collect → Train → Evaluate → Deploy → Loop”; if no reliable image is available, draw a native flowchart with feedback arrows.

---

## Slide 07｜GR00T’s data silos and data pyramid

**Page type**: Data-pyramid figure + three explanations

**Title**: GR00T faces not a single dataset, but multi-source data silos

**Three explanations**:

- Real World Data, Synthetic Data, and Web Data / Human Videos sit at different data layers
- Action supervision, embodiment, and schema from different sources are not naturally compatible
- The role of data synthesis is to bring coverage expansion back under a unified training contract, not to simply stack samples

**Page conclusion**: GR00T’s data pyramid shows that “many sources” is not the same as “can mix-train directly”; a unified schema, modalities, and embodiment tags are required in between.

**Assets**:

`$WORKSPACE/<local-path>`

**Sources**: GR00T N1 Technical Report.

**Suggested figure**: Keep the large data-pyramid figure on the left; on the right, three explanations: “different sources, different supervision, cannot mix-train directly.”

---

# Part 2: What a trainable embodied trajectory consists of

## Slide 08｜Part 2 section page

**Page type**: Section opener

**Title**: What a trainable embodied trajectory consists of

**Subtitle**: From vision, state, language, action, and time to the VLA interface

**Page role**: Make clear that Part 2 explains, via data structure and training interface, “why video alone cannot constitute embodied training data.”

---

## Slide 09｜Five data contracts

**Page type**: Five-item infographic

**Title**: Robot training data is more than a video clip

| Contract | Typical contents | Role |
|---|---|---|
| Vision | RGB, depth, multi-view, point cloud | Describe scene and interaction change |
| State | Joints, end-effector pose, gripper, base | Describe the robot’s own state |
| Language | Task instruction, steps, goal state | Specify task semantics |
| Action | Joints, end-effector, gripper, whole-body action chunk | Train control outputs |
| Time | frame, timestamp, episode, frequency | Bind multimodal temporal alignment |

**Supplemental metadata**: Camera intrinsics/extrinsics, coordinate frames, robot type, field mapping, statistics, task labels, data-source labels.

**Suggested figure**: Leave space for a real robot frame; annotate vision, state, language, action, and time around it.

---

## Slide 10｜Action dimensions and embodiment

**Page type**: Embodiment-type comparison

**Title**: Even when both are called `action`, different robots mean different things

**Manipulators and mobile manipulation**:

- Single arm: end-effector 6D + gripper, or per-joint control
- Dual arm: left and right arms modeled separately and kept synchronized
- Mobile manipulation: arm actions + base velocity

**Humanoids and dexterous hands**:

- Dual arms, torso, head, and legs form high-dimensional whole-body control
- Dexterous hands further include multi-finger joints or low-dimensional gesture primitives
- Coordinate frames, control frequency, and normalization must stay synced with the embodiment

**Page conclusion**: Whether fingers, legs, waist, and head enter `action` depends on the task and controller; some parts appear only as state inputs.

**Suggested figure**: Use four robot outlines—single-arm, dual-arm, humanoid, mobile manipulation—and mark action dimensions next to the corresponding parts.

---

## Slide 11｜LeRobot data contract

**Page type**: File-structure diagram + three notes

**Title**: Every file in the folder describes part of the trajectory

**Three notes**:

- MP4 stores observation frames
- Parquet stores state, action, and time indices
- Metadata defines task, embodiment, field mapping, and statistics

**Assets**:

`$WORKSPACE/<local-path>`

**Sources**: LeRobot v2 data format.

**Suggested figure**: File-structure diagram takes about two-thirds of the page; on the right, three arrows explain the roles of MP4, Parquet, and metadata, and highlight `modality.json` and `stats.json`.

---

## Slide 11A｜Actual tensors of one episode

**Page type**: Single-trajectory sample + field notes

**Title**: Bring the abstract data contract down to one readable episode

**Page claim**: A training sample is not a video file; it is mutually indexable multimodal tensors and metadata on the same timeline.

**Trajectory sample (schematic schema)**:

```yaml
observation.images.ego_view: [T, H, W, 3]
observation.state:            [T, D_state]
action:                       [T, D_action]
task:                         "put the object in the box"
timestamp:                    [T]
episode_index:                7
```

**How fields are used**:

- `observation.images` describe the scene and interaction change at each timestep
- `observation.state` describe the robot’s own state—joints, end-effector, gripper, or base
- `action` is the control target the policy must predict; dimensionality is set by embodiment
- `timestamp` and `episode_index` bind video frames, action windows, and task boundaries

**Visual points (no more than 5)**:

- Use one horizontal timeline to connect `frame_t`, `state_t`, and `action_t`
- Use color to separate observation, supervision signal, and index fields
- On the right, show a short excerpt of `modality.json` / `stats.json` fields
- At the bottom, mark “missing action → vision-only learning; missing time → cannot align supervision”

**Assets / evidence**:

- Schema: `../evidence/schemas/lerobot_episode_minimum.json`
- File-structure diagram: `../evidence/flowcharts/page14_idm_gr00t_pipelines/lerobot_file_architecture.png`
- Field-role basis: LeRobot v2 data format; concrete experiment fields are in the workspace handoff document §3.2–3.3

**One-line takeaway**: Only when vision, state, action, language, and time correspond frame-by-frame inside the same episode does a sample meet the basic condition for entering a VLA DataLoader.

---

## Slide 12｜How a VLA consumes trajectories

**Page type**: Model architecture diagram + right-side points

**Title**: GR00T turns vision, language, and state into action chunks

**Key points**:

- Vision and language enter the model backbone
- State and embodiment tag constrain action semantics
- The action head outputs an executable action chunk

**Model abstraction**:

```text
(current vision, language, embodiment state, embodiment) → future action chunk
```

**Assets**:

`$WORKSPACE/<local-path>`

**Sources**: GR00T N1 Technical Report.

**Suggested figure**: Keep the GR00T architecture diagram as the main figure; on the right, rephrase the points into plain language: “what was seen / what to do / how the robot is now / how the output moves.”

---

# Part 3: Method taxonomy for embodied AI data synthesis

## Slide 13｜Part 3 section page

**Page type**: Section page

**Title**: Embodied data synthesis is not a single linear pipeline, but multiple input–output paths

**Subtitle**: Compare uniformly by environment, generated object, and action-supervision source.

**Suggested figure**: On the section page, show only four keywords for the four method families and one branching line; style follows the reference PPT’s “technical route 1/2/3/4” divider pages.

---

## Slide 14｜Four main method families and two cross-cutting evaluation layers

**Page type**: Four-method catalog + cross-cutting evaluation layer

**Title**: Part 3 first presents four main method families, then compares action supervision and quality gates uniformly

**Four main method families**:

- A Simulation and trajectory recombination: simulation expert trajectories, MimicGen
- B Action-free video world model + IDM / latent action
- C Action-conditioned world model
- D World-Action Model (WAM)

**Part 3 page order**:

| Order | Page | What it covers |
|---|---|---|
| 1 | Slide 14 | Four main method families and two cross-cutting evaluation axes |
| 2 | Slide 15 | First distinguish four levels: “video, action-conditioned video, pseudo-action, full trajectory” |
| 3 | Slide 16–17 | Method A: simulation / expert trajectories and demonstration recombination |
| 4 | Slide 18 | Human video as a supplemental data source, explaining the action-supervision gap |
| 5 | Slide 19–21 | Methods B/C: action-free video + IDM, and action-conditioned world models |
| 6 | Slide 22 | Method D: directional difference between WAM and IDM |
| 7 | Slide 23–26 | Hybrid closed loop, method matrix, quality gates, and mainstream trends |

**Two cross-cutting evaluation layers**:

- Hybrid closed loop: how different methods collaborate
- Quality gates and mainstream trends: what kind of data can be accepted

**Page conclusion**: Part 3 classifies by generated object and action-supervision source; MimicGen belongs under “simulation and trajectory recombination”; human video is explained separately as a supplemental data source and is not listed alongside the four main families.

**Suggested figure**: Use four branching arrows: simulation/recombination, action-free video + IDM, action-conditioned video, WAM; give each family only one representative project schematic.

---

## Slide 15｜Four data levels

**Page type**: Four-column comparison

**Title**: Ask first: is this video, or a trajectory?

| Level | Generation process | Action supervision | VLA usability |
|---|---|---|---|
| Vision only | Text / first frame → video | No control supervision | Usually no |
| Action-conditioned video | Real / planned actions → future video | Actions come from outside | Must verify the video follows the actions |
| Pseudo-action trajectory | Video → IDM / latent action | Model pseudo-labels | Depends on label quality |
| Full trajectory | All five contracts present | Structured actions | Can enter the training interface |

**Suggested figure**: Four columns with small icons for video frames, action arrows, video + pseudo-action, and a full data package; at the bottom, an arrow from “not directly trainable” to “can enter the interface.”

---

## Slide 16｜Method A-1: Simulation and expert trajectories

**Page type**: Approach / boundary left–right comparison

**Title**: Simulation can generate frames, state, and actions together

**Approach**: Isaac Sim, MuJoCo, SAPIEN, RoboSuite, LIBERO; scripts, planners, or expert policies produce trajectories; domain randomization expands scene coverage.

**Strengths**: Reliable action supervision, easy to scale, complete state.

**Risks**: Contact, materials, sensors, and dynamics leave a sim2real gap.

**Acceptance**: Simulation success rate, collision rate, trajectory executability, real-robot transfer success rate.

**Presenter note**: First explain in one sentence that “the simulator knows where every robot joint is,” then discuss the sim2real gap; do not open by listing simulator names.

**Asset slot**: Prefer screenshots or official flowcharts of “scene randomization → expert rollout → trajectory export” inside a simulator; if no suitable image exists, use a native three-step flowchart and do not let low-resolution paper screenshots dominate the visual.

---

## Slide 17｜Method A-2: MimicGen and demonstration recombination

**Page type**: Input—mechanism—output

**Title**: MimicGen turns one demonstration into many scenes

**Input and mechanism**: Real / simulated demonstrations; segment subtasks by object-relative pose; after scene randomization, transform, stitch, and replay.

**Output and risks**: Keeps executable actions and state structure; composition space is limited by skill primitives; replay failures and collisions must be filtered out.

**Action-supervision source**: Demonstration trajectories after retargeting and replay.

**Sources**: MimicGen paper / official implementation.

**Suggested figure**: A sequence of “one original demo → three different object poses/scenes → three replay trajectories,” emphasizing that actions come from demonstration retargeting.

---

## Slide 18｜Supplemental data source: human video in robot learning

**Page type**: Conversion path / risk left–right comparison

**Title**: Human video can teach the task, but cannot directly teach the robot how to move

**Conversion path**: Hand / human pose estimation, object tracking, 3D reconstruction, contact inference, robot retargeting, language-step completion.

**Risks**: Viewpoint and occlusion create action ambiguity; human motion is not equivalent to the robot control space; simulation or real-robot executability checks are required.

**Action-supervision source**: Pose estimation, optimization, and robot replay—not provided directly by the raw video.

**Suggested figure**: Three-frame story: human demonstration → hand / body keypoints → robot replay; mark “retargeting required” in the middle.

---

## Slide 19｜Method B-1: Action-free world models

**Page type**: Three-column flow

**Title**: Action-free video models only answer “what might happen next”

**Input**: Task text, first frame, and initial scene.

**Generated object**: Possible visual futures; no robot actions are produced directly.

**Completion path**: IDM recovers actions, then packages them into a full trajectory.

**Typical routes**: DreamGen / Cosmos Predict2 action-free paths.

**Suggested figure**: First frame on the left, three to five generated keyframes expanding to the right; separately annotate below “action supervision missing; IDM required.”

---

## Slide 20｜Method C: Action-conditioned world models

**Page type**: Wide flowchart

**Title**: Action-conditioned models answer “what will be seen after executing this action set”

**Flow**: Real-trajectory / planner actions + first frame → Action Conditioner → Cosmos Predict2 → action-conditioned future video.

**Key points**:

- Actions come from real trajectories, a planner, or a policy
- The model learns `observation + action → future observation`
- No IDM is needed, but action following and physical consistency still must be verified

**Assets**:

`$WORKSPACE/<local-path>`

**Sources**: Cosmos Predict2 action-conditioned, V-JEPA 2-AC.

**Suggested figure**: Overlay real action arrows or end-effector trajectories between the first frame and future frames; leave space at the lower right for “actions from real trajectories / planner.”

---

## Slide 21｜Method B-2: IDM / latent action recovery

**Page type**: Wide flowchart

**Title**: IDM then answers “what action can be inferred from the visual change”

**Flow**: Video → multi-frame vision and embodiment conditioning → 16-step action chunk → denormalization / field recovery / sliding-window average → episode.

**Key points**:

- Input multi-timestep vision and embodiment conditioning
- Output a fixed-length action chunk
- Written-back actions are model pseudo-labels, not real action logs

**Assets**:

`$WORKSPACE/<local-path>`

**Sources**: DreamGen IDM code / README.

**Suggested figure**: Connect consecutive video frames to a 16-step action-chunk curve, then to a LeRobot episode; mark “pseudo-action” in a conspicuous color.

---

## Slide 22｜Directional difference between WAM and IDM

**Page type**: Three small model figures + direction comparison

**Title**: WAM uses world representations directly for action prediction—the opposite direction of IDM

**Direction comparison**:

```text
IDM: future visual change → action
WAM: current vision / world features → action
```

**Shared constraints**: Action space, input frame count, time window, and embodiment schema must align.

**Models**: FastWAM, LingBot-VA, Mimic-Video.

**Assets**:

- `$WORKSPACE/<local-path>`
- `$WORKSPACE/<local-path>`
- `$WORKSPACE/<local-path>`

**Suggested figure**: Keep only the most core segment of each of the three project figures; at the bottom, use bold arrows to contrast “IDM: future vision → action” and “WAM: world representation → action,” avoiding full long figures shrunk too small.

---

## Slide 23｜Hybrid closed loop

**Page type**: Horizontal flow

**Title**: In engineering practice, several methods are usually composed into one closed loop

**Flow**: Real trajectories calibrate → simulation adds structure and scale → world models add visual change → IDM/WAM add or consume actions → automatic quality gates → VLA training → failed samples flow back.

**Page conclusion**: Different methods own different responsibilities; one method cannot replace the entire data loop.

**Suggested figure**: Use a ring flow of “real-data anchor — simulation for scale — world model for vision — action module — quality gate — training — feedback.”

---

## Slide 24｜Action-supervision source comparison

**Page type**: Method matrix

**Title**: When comparing methods, first ask whether action supervision is reliable

| Method | Action source | Can train VLA directly | Main value |
|---|---|---|---|
| Simulation / expert | Simulator or controller | Yes | Scale and structure |
| MimicGen | Demonstration retargeting | Yes | Task composition |
| Human video | Pose / retargeting | Conditional | Scene coverage |
| Action-free world model | None; needs IDM | No | Visual futures |
| Action-conditioned world model | Real / planned actions | Conditional | Action–vision alignment |
| IDM | Model pseudo-labels | Conditional | Fill in action supervision |
| WAM | Trajectory supervision | Yes | Direct action prediction |

**Suggested figure**: Add an “action source” icon column to the table, using four icons: real trajectory, simulator, IDM, planner.

---

## Slide 25｜Quality gates

**Page type**: Six-step flow

**Title**: Synthetic data must pass six gates; only then look at control gains

**Six layers**:

1. Files and decoding
2. Visual consistency
3. Temporal alignment
4. Action / state legality
5. Training load
6. Policy success rate

**Page conclusion**: Image quality, video similarity, and loss alone cannot prove that data is useful.

**Suggested figure**: Give the six gates icons for a video player, frame timeline, action curve, schema file, DataLoader, and robot rollout.

---

## Slide 26｜Mainstream routes and the future

**Page type**: Current mainstream / future directions

**Title**: The mainstream is not a single model, but a hybrid route

**Current mainstream**: Real trajectories as the control anchor; simulation provides structured actions and scale; generative models expand vision, scene, and long-tail coverage.

**Future directions**: Action-conditioned world models, digital twins, simulated actions + neural rendering, cross-embodiment schema, failure-driven generation, evaluation by downstream success rate.

**Suggested figure**: On the left, three stacked layers for “real anchor / simulation scale / generative vision”; on the right, a timeline for future trends.

---

# Part 4: Engineering validation and deployable boundaries

## Slide 27｜Case-study section page

**Page type**: Section page

**Title**: Engineering cases: two video-synthesis pipelines

**Subtitle**: DreamGen + IDM + GR00T; Cosmos Action-Conditioned Bridge.

**Suggested figure**: On the section page, show only the start and end nodes of the two simplified pipelines—DreamGen + IDM on the left, real actions + Cosmos on the right; do not pack result figures onto the section page.

---

## Slide 28｜DreamGen end-to-end pipeline

**Page type**: Native single-row flow

**Title**: Case 1 runs through “video generation—action recovery—trajectory packaging—VLA fine-tuning”

**Flow**: First frame + instruction → DreamGen video → IDM pseudo-actions → LeRobot trajectory → GR00T fine-tuning.

**Page conclusion**: The measured focus is not video count, but whether the five contracts can connect through to training load.

**Sources**: Local DreamGen / GR00T code and run records.

**Suggested figure**: Beside each node, leave a small asset slot: first frame, generated frames, action curve, data directory, training curve; keep the main flow as native editable arrows.

---

## Slide 29｜Text-conditioned video results

**Page type**: Input first frame + generated keyframes

**Title**: Text-conditioned video validates the generation path from task semantics to visual futures

**Key points**:

- Generated 126 videos
- Each trajectory must use a matching first frame and instruction
- Frame usability still requires joint evaluation of task and action quality

**Assets**:

- `$WORKSPACE/<local-path>`
- `$WORKSPACE/<local-path>`

**Suggested figure**: One first frame on the left, 3–5 generated keyframes on the right; leave space below for “task text” and “generation count”; do not shrink keyframes into one tiny thumbnail.

---

## Slide 30｜IDM action write-back

**Page type**: Wide flowchart

**Title**: When IDM writes actions back, fields, statistics, and time windows must stay in sync

**Flow**: 126 MP4s + task text → preprocessing and view alignment → LeRobot `.data` → IDM multi-frame inference → denormalization and overlapping-window average → `.data_idm` episode.

**Key points**: Multi-frame conditioning predicts a 16-step action chunk; restore action scale; average overlapping windows, then write back.

**Assets**:

`$WORKSPACE/<local-path>`

**Suggested figure**: Under the wide flowchart, leave a small action-curve window explaining where the 16-step action chunk, denormalization, and sliding-window average each happen.

---

## Slide 31｜GR00T’s unified data interface

**Page type**: Data-layer diagram

**Title**: GR00T uses a unified data interface to accept multi-source, multi-embodiment trajectories

**Key points**:

- Real, simulation, human video, and Neural Trajectories are different data sources
- Only after a unified schema and embodiment tags can they enter the same training interface
- Fine-tuning is only one of the complete trainable paths

**Assets**:

`$WORKSPACE/<local-path>`

**Suggested figure**: Put the supervision matrix on the left; on the right, leave space for a three-stage arrow: “data sources → unified modality/schema → GR00T action head.”

---

## Slide 31A｜GR00T’s original trainable path

**Page type**: General training closed-loop diagram + current case positioning

**Title**: DreamGen is only one data source; GR00T itself has a complete general training path

**Page claim**: GR00T’s core is unifying multi-source embodied data into a trainable interface, then iterating the policy via pretraining, task post-training, and rollout; the current experiment covers only the “synthetic-trajectory ingest + post-training” segment.

**General path**:

```text
Real trajectories / simulated trajectories / human video / Neural Trajectories
        → Unified LeRobot schema + embodiment adapter
        → General VLA pretraining
        → Target-robot or task post-training
        → Simulation / real-robot rollout validation
        → Failed-sample feedback and data re-collection
```

**Boundaries to make clear**:

- GR00T is a VLA training and action-prediction system; it is not the same as DreamGen
- DreamGen provides candidate visual futures or Neural Trajectories; it cannot replace schema alignment
- Cosmos action-conditioned is an independent video-generation path; action conditioning comes from external trajectories
- The current case does not cover general pretraining or rollout-gain evaluation

**Visual points (no more than 5)**:

- Draw a six-node closed loop; highlight `schema/adapter` as the shared entry
- Use a dashed box to mark “scope covered by this experiment”
- Use different colors for pretraining and post-training so they are not seen as one step
- Rollout failures return to the data side along the feedback arrow

**Assets / evidence**:

- GR00T flowchart: `../evidence/flowcharts/page14_idm_gr00t_pipelines/gr00t_pipeline.png`
- Training-interface reference: `../evidence/flowcharts/page14_idm_gr00t_pipelines/gr00t_01_training_pipeline.png`
- Training-path basis: GR00T N1 Technical Report; data layers and boundaries are in `../manifests/source-of-truth.md`

**One-line takeaway**: This project validates one ingest slice of GR00T’s general path; do not equate one synthetic-data fine-tune with full VLA capability or policy gains.

---

## Slide 32｜GR00T’s current training interface

**Page type**: Wide flowchart

**Title**: The current measured pipeline feeds synthetic trajectories into GR00T as a LeRobot dataset

**Flow**: `.data_idm` → DataConfig → DataLoader → GR00T-N1-2B → post-training fine-tune → checkpoint.

**Key points**: Dataset ID, embodiment tags, modality mapping, state/action dimensions, and statistics must match the config; loss cannot replace success rate.

**Assets**:

`$WORKSPACE/<local-path>`

**Suggested figure**: Under the wide flowchart, reserve space for a small config screenshot showing key fields from `DataConfig`, `modality.json`, or `stats.json`; do not show large code blocks.

---

## Slide 33｜Case 1 results

**Page type**: Result figure + three pieces of evidence

**Title**: Case 1 has produced 126 episodes with pseudo-actions, and the training pipeline can read them

**Verified**:

- 126 videos correspond to 126 IDM episodes
- Format conversion and GR00T data loading completed
- Still missing real-task success-rate controls

**Assets**:

`$WORKSPACE/<local-path>`

**Suggested figure**: Beside the result figure, leave a small count-metric area with only “126 videos / 126 episodes / loaded by GR00T”; do not write them as policy gains.

---

## Slide 33A｜DreamGen experiment card: config, evidence, and boundaries

**Page type**: Three-column experiment card

**Title**: This experiment ran data ingest through, but has not yet answered control gains

**Page claim**: Show run config, confirmed engineering facts, and still-open questions side by side, so “pipeline completed” is not misread as “policy effective.”

**Config**:

- Input / output: 126 videos → 126 IDM episodes; LeRobot `.data_idm`
- Embodiment and training: GR1; GR00T N1-2B; 20,000 steps; 2 GPU
- Data interface: `gr1_arms_waist`, `decord`, batch size 8/GPU; save interval 1,000 steps

**Already proven**:

- Video generation, preprocessing, and IDM action write-back completed
- 126 episodes can be read by the GR00T DataLoader
- The model completed backprop and reached 20k steps; the loss curve has been exported

**Not yet proven**:

- Synthetic trajectories outperform real or simulated data
- Gains in rollout success rate, robustness, or cross-scene generalization
- IDM pseudo-actions are equivalent to real control logs

**Visual points (no more than 5)**:

- Three column titles fixed as “Config / Proven / Not yet proven”
- Config column uses small number cards for `126 / 126 / 20k`
- Proven column uses solid checkmarks; pending column uses blank placeholders
- At the bottom, add an evidence boundary line: `loss drop ≠ control gains`

**Assets / evidence**:

- Training curve: `../evidence/plots/gr00t_eval175_20k_loss.png`
- Counts and status: `../manifests/claim-status.md` (S1–S5)
- Artifact boundaries: `../manifests/artifacts.md` (A2, A4, A7); detailed config is in the workspace handoff document §6.3–6.4

**One-line takeaway**: 20k fine-tuning proves that data and the training interface can run; control effects must be answered by independent rollouts against real/simulation baselines.

---

## Slide 34｜GR00T loss curve

**Page type**: Curve figure + evidence boundary

**Title**: GR00T trained to 20k steps, but a loss drop does not mean the policy has improved

**Curve note**: Proves data can load, gradients can update, and training can continue.

**Not yet proven**: Needs rollouts against the same baseline; final metrics should be success rate, robustness, and generalization.

**Assets**:

`$WORKSPACE/<local-path>`

**Suggested figure**: Beside the curve, leave space for same-baseline or rollout success rate; until control data exists, keep a “training evidence” label and do not add an “effect improved” arrow.

---

## Slide 35｜Cosmos Bridge action-conditioned pipeline

**Page type**: Native dual-input flowchart

**Title**: Case 2 uses real Bridge actions directly to condition future-video generation

**Input**: Bridge test/13 first frame + real annotation action sequence.

**Flow**: First frame, real action → Action Conditioner → Cosmos Predict2 2B → generate future video.

**Page conclusion**: Action labels reuse the real trajectory and do not go through IDM; dual A100 cards ran the official inference path.

**Sources**: Cosmos Predict2 README / local run records.

**Suggested figure**: On the left of the native dual-input flowchart, place a first-frame thumbnail and an action-sequence thumbnail; leave space on the right for model output; highlight the action source with a “real annotation” tag.

---

## Slide 36｜Cosmos Bridge results

**Page type**: Action curve + video keyframes

**Title**: The action-conditioned pipeline has generated matching video, but currently only a single sample is validated

**Results**:

- Input 24 frames, 640×480, 3 FPS
- Output 13 frames, 640×480, 4 FPS
- Actions come from real annotation; no IDM

**Assets**:

- `$WORKSPACE/<local-path>`
- `$WORKSPACE/<local-path>`

**Suggested figure**: Action curve on the left, generated video keyframes on the right, aligned on the same timeline in the middle; leave space below for input/output frame counts, resolution, and FPS.

---

## Slide 37｜Engineering evidence boundary

**Page type**: Proven / not yet proven

**Title**: Engineering validation established pipeline evidence, but has not crossed the downstream-gain boundary

**Already proven**: Two official/code paths can run; video, action, LeRobot, and the training interface can connect; GR00T can read and train on synthetic trajectories.

**Not yet proven**: Generated trajectories outperform real or simulated data; a single Bridge sample represents overall quality; GR00T, WAM, or real-robot success rates improved.

**Suggested figure**: Use “Proven / Not yet proven” two columns with a clear evidence boundary line in the middle; leave blank placeholders for unfinished rollout metrics—do not invent numbers.

---

## Slide 37A｜Four-layer acceptance framework

**Page type**: Layered quality gates

**Title**: Acceptance of data synthesis must climb from “can open” to “can control”

**Page claim**: Format completeness and training convergence are only prerequisites; only when downstream rollout, robustness, and generalization pass can one judge whether synthetic data is worth keeping.

**Four quality-gate layers**:

1. **L0 Data integrity**: MP4, Parquet, task text, metadata, timestamp, and episode counts/boundaries are consistent
2. **L1 Trajectory consistency**: Frame-to-frame visual change matches state/action direction; actions have no NaN, out-of-range values, or clear jumps; contact relations are plausible
3. **L2 Training validity**: DataLoader can read; shape/dtype/schema align; gradient updates are normal; checkpoints can resume
4. **L3 Control validity**: Simulation / real-robot rollout success rate, robustness, out-of-task generalization, and real deployment performance meet targets

**Data judgment**:

- Pass L0–L2: may be called “trainable candidate data”; must not be called effective policy data
- Pass L3: only then eligible for “downstream gain” conclusions and mix-ratio decisions
- Fail any layer: keep the failure type and feed back into cleaning, regeneration, or collection strategy

**Visual points (no more than 5)**:

- Draw a four-step staircase or four gates progressing from integrity to control validity
- Give each layer a check object: file, curve, DataLoader, rollout
- Draw a thick boundary between L2 and L3 labeled “training evidence ≠ control evidence”
- Leave space at the lower right for later real-only / synthetic-only / mixed control results

**Assets / evidence**:

- Minimal schema: `../evidence/schemas/lerobot_episode_minimum.json`
- Quality-gate basis: `../manifests/claim-status.md`, `../manifests/artifacts.md`
- Executable check entry points: `../scripts/inspect_parquet.py`, `../scripts/check_manifests.py`

**One-line takeaway**: The first two layers answer “is the data broken”; the third answers “can training run”; the fourth answers “is the data useful.”

---

## Slide 38｜WAM interface matrix

**Page type**: Native table

**Title**: WAM is a potential consumer of synthetic data, but interfaces must still be verified model by model

| Model | Main inputs | Action interface | Verify first when integrating |
|---|---|---|---|
| FastWAM | Video representations | Direct action prediction | Frame count, feature layers, action window |
| LingBot-VA | Vision, language, state | Joint causal action | State fields, embodiment tags |
| Mimic-Video | Cosmos features | Action decoding | Feature interface, statistics |
| Unified validation | DreamGen trajectories | Target-model schema | Load → error → rollout |

**Page conclusion**: DreamGen trajectories are not naturally compatible with every WAM; schema must be checked model by model.

**Suggested figure**: Under the table, leave a three-step validation area: offline load, action error, rollout; reserve space at each step for later experiment results.

---

## Slide 39｜Seven-point summary

**Page type**: Summary page

**Title**: Summary: the core of data synthesis is forming a verifiable data closed loop

**Seven conclusions**:

1. The object of data synthesis is verifiable embodied trajectories, not video alone.
2. It sits between collection / data engineering and model training, and connects deployment feedback.
3. A full trajectory at least satisfies the five contracts: vision, state, language, action, and time.
4. Action dimensionality is set by embodiment; fingers, legs, waist, and base must not be omitted by default.
5. Method differences center on generated object and action-supervision source, not on whether frames look realistic.
6. The current mainstream is a hybrid route of “real data as anchor + simulation for structure + world models for vision.”
7. Final evaluation must return to rollout success rate, robustness, and generalization.

**Suggested figure**: On the summary page, use one closed-loop arrow stringing “real data → synthesis → quality gates → training → rollout → feedback,” with only the keywords of the seven conclusions beside it.

---

## Slide 40｜Closing page

**Page type**: Closing page

**Title**: Thanks

**Subtitle**: Survey of embodied AI data synthesis methods

---

# Uniform constraints when generating the PPT

1. Each page keeps a single claim; titles use conclusion sentences, not internal working jargon.
2. Parts 1–2 stay at popularization density; Part 3 uniformly explains methods as “input—model—output—action source—strengths—risks—evaluation”; Part 4 clearly separates verified from pending.
3. Images are evidence or explanation only; do not let images replace pipeline text; wide figures use full-width layout and must not be shrunk into unreadable thumbnails.
4. DreamGen + IDM actions are pseudo-actions; Cosmos Action-Conditioned Bridge actions come from real annotation; the two must not be conflated.
5. A GR00T loss drop only proves that training can continue; it is not a policy-gain conclusion.
6. When new experiment results are needed, prefer the reserved whitespace on Slides 31–35; do not break the earlier method framework.

# Summary framing

> The core of embodied AI data synthesis is not generating more video. It is, under a unified data contract, filling in tasks, scenes, embodiments, and action supervision that real data struggles to cover, and accepting results layer by layer through executability, training load, and downstream control gains.

Current measured runs have proven that two pipelines can operate:

- DreamGen → IDM → LeRobot → GR00T: after video generation, IDM fills in pseudo-actions, then enters VLA training;
- Bridge first frame + real action → Cosmos Action-Conditioned: actions come from the real trajectory; Cosmos generates the corresponding visual future.

Not yet proven: that synthetic trajectories outperform real or simulated data, or that GR00T / WAM / real-robot success rates have improved. Those conclusions must come from later rollouts and controlled experiments.

# Asset directory

PPT image assets live uniformly at:

`$WORKSPACE/<local-path>`

Original PPT read-back manuscript:

[formal report v1 (historical local draft)]($WORKSPACE/embodied-data-synthesis-formal-report-v1.md)

Detailed research manuscript:

[research survey (historical local draft)]($WORKSPACE/embodied-data-synthesis-research-survey.md)
