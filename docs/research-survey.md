# Embodied data synthesis — research survey (cleaned)

> Migrated from the local survey. Absolute host paths replaced with `` / `` / `` placeholders.
> Canonical narrative for slides remains `docs/presentation-source.md`.

# Survey of Embodied Data Synthesis Methods

> Research anchor: embodied data synthesis methods, not a standalone introduction to DreamGen.
>
> Core judgment: the goal of embodied data synthesis is not simply to increase video count. It is to close coverage, supervision, and cost gaps in real data around five data contracts—vision, state, language, action, and time—and ultimately improve VLA training and generalization.

## 0. Reading scope and evidence boundaries

This document consolidates existing local materials on DreamGen, GR00T N1, WAM, and Cosmos-Predict2, plus a completed Cosmos action-conditioned Bridge single-sample inference experiment.

Key local sources:

- `$WORKSPACE/01_Research\DreamGen-Brief.md`
- `$WORKSPACE/01_Research\GR00T-N1.md`
- `$WORKSPACE/01_Research\dreamgen-code.md`
- `$WORKSPACE/DreamGen-GR00T-and-Three-WAM-formal-presentation-v2-full.md` (historical Chinese draft filename)
- `$TEMP/<handoff>`

This document distinguishes four kinds of evidence:

| Tag | Meaning |
|---|---|
| Official / paper | From official README, code, paper, or data card; usable as method facts |
| Code-confirmed | Confirmed in current repository code, configs, or run logs |
| Engineering run | Operations and outputs actually executed locally or remotely |
| Pending verification | Reasonable inference, not stated in public materials, or downstream experiments not yet done |

Special note: finishing 126 MP4 generations is not task success; IDM-written actions are not real actions; completing a GR00T 20K fine-tune is not policy gain; running Bridge test/13 does not mean GR1 or other embodiments are verified.

## 1. What embodied data synthesis is

### 1.1 From “data augmentation” to “trajectory generation”

Ordinary visual data augmentation usually only changes color, crop, scale, or noise, without changing sample semantics or labels. Embodied data synthesis must generate a time-varying interaction process: what the robot saw, what state it was in, what task it received, what actions it executed, and whether these signals correspond on the same timeline.

A trainable embodied trajectory can be abstracted as:

```text
trajectory = {visual observations, proprioceptive state, language task, action sequence, time indices, metadata}
```

Synthesis may generate only part of this, or a full trajectory:

| Generated object | Example | Directly usable as robot action supervision? |
|---|---|---|
| Image / video | Text- or first-frame-to-video | Usually no |
| Action sequence | Action diffusion, trajectory optimization | Needs matching vision and state |
| Simulation trajectory | Simulator scripts or demos | Usually yes |
| Action-conditioned video | First frame + real actions → future video | Actions are traceable, but must verify the video follows them |
| Full synthetic trajectory | Vision, state, language, action, and time all aligned | Can enter a VLA data pipeline, but still needs quality gates |

Therefore, “generated a robot video” is not automatically equivalent to “generated robot training data.”

### 1.2 Why synthesis is needed

Real robot data usually depends on human teleoperation or real deployment collection, with four shared bottlenecks:

1. **High cost**: Equipment, site, labor, and safety costs stack; collection throughput is limited.
2. **Narrow coverage**: Tasks, objects, backgrounds, lighting, viewpoints, and failure cases are hard to cover fully.
3. **Incomplete supervision**: Human videos often have rich vision and language, but no robot joint actions.
4. **Strong embodiment dependence**: Changing the robot, camera, or action interface can make old data unusable as-is.

The value of data synthesis is not to replace all real data, but to lower the marginal cost of “teleoperate again for every new task” and to fill long-tail scenes that real data struggles to cover.

### 1.3 Core problems a synthesis system must solve

A qualified synthesis system must at least address:

- **Coverage**: Are new tasks, objects, backgrounds, viewpoints, and failure states covered?
- **Supervision**: Do generated videos have credible action, state, and time labels?
- **Consistency**: Did the action actually cause the visual change? Does state match the action?
- **Embodiment**: Are action fields, camera layout, coordinate frames, statistics, and embodiment tags consistent?
- **Temporality**: Are video frames, timestamps, action windows, and episode boundaries aligned?
- **Downstream**: Does synthetic data help VLA or WAM training, rather than pollute the training distribution?

## 2. Where data synthesis sits in the embodied AI industry chain

```mermaid
flowchart LR
    A[Robots and sensors] --> B[Teleop / real deployment collection]
    B --> C[Cleaning, annotation, time alignment]
    C --> D[Formatting and quality checks]
    D --> E[Data synthesis and expansion]
    E --> F[VLA / world model / policy training]
    F --> G[Sim evaluation and real deployment]
    G --> H[Failure cases and new needs flow back]
    H --> B
    H --> E
```

### 2.1 Upstream: where data comes from

- Real robot teleoperation: actions and state are most trustworthy, but costly.
- Human video: rich tasks and scenes, but usually no robot actions.
- Simulators: state and actions are naturally readable and scalable, but there is a sim2real gap.
- Existing robot datasets: provide real-distribution anchors and embodiment interfaces.

### 2.2 Midstream: what data synthesis does

Data synthesis sits between “data engineering” and “model training,” and mainly does three kinds of work:

1. Expand task and scene scale via simulation or trajectory recombination.
2. Use video world models to generate visual futures that are hard to collect in the real distribution.
3. Convert action-free visual data into latent actions, pseudo-actions, or executable action supervision.

### 2.3 Downstream: how data creates value

Synthetic data ultimately enters one or more of:

- VLA pretraining or embodiment-specific post-training.
- IDM, action decoder, or policy model training.
- WAM-style video-to-action model training or fine-tuning.
- Simulation policy evaluation, data filtering, and failure resampling.
- Coverage testing before real robot deployment.

The industrial loop is not a one-shot “collect → synthesize → train” pipeline, but “deployment failure → find coverage gaps → generate targeted data → retrain and verify.”

## 3. What embodied data looks like

### 3.1 Five data contracts

| Contract | Typical fields | Role | Main consumers |
|---|---|---|---|
| Vision | RGB, depth, segmentation, point clouds, multi-view, wrist cameras | Describe scene, objects, and interaction change | VLM, visual encoders, world models |
| State | Joint position/velocity/torque, end-effector pose, gripper, base, human state | Describe the robot’s own state | VLA state encoders, controllers |
| Language | Task instruction, steps, goal state, failure description | Specify task and semantic goals | VLM, task-conditioning modules |
| Action | Joints, end-effector pose, gripper, whole body, base velocity | Train control outputs | Action heads, IDM, controllers |
| Time | timestamp, frame index, episode, frequency, action chunk | Bind multimodal data to the same moment | Datasets, samplers, sliding windows |

Beyond these, metadata is needed for interpretability: camera intrinsics/extrinsics, coordinate frames, robot type, field mapping, normalization statistics, task labels, and data-source labels.

### 3.2 Action dimensions for different robots

Action dimension is not a fixed “7D.” It depends on embodiment and control interface:

| Embodiment type | Possible action fields | Notes |
|---|---|---|
| Single-arm end-effector control | `dx, dy, dz, droll, dpitch, dyaw, gripper` | Common in Bridge-style data: 6D end-effector delta + gripper |
| Single-arm joint control | position/velocity/torque per joint | Dimension equals joint count; may include gripper joints |
| Dual-arm | `left_arm.*` + `right_arm.*` + dual grippers | Two action sets must be mapped separately and kept in sync |
| Humanoid | Dual arms, torso, head, fingers, legs, base | High whole-body DoF; usually needs field grouping and masks |
| Mobile manipulation | Arm actions + `base_x/base_y/base_yaw` or velocities | Must handle manipulation and mobility timing together |
| Human video | Hand/body pose or latent action | Usually not robot control space; needs retargeting |

State and action need not use the same representation. For example, state may be absolute joint positions while action is relative pose deltas; rotation may use Euler, axis-angle, or 6D rotation. Without explicit field slicing, coordinate frames, and control semantics, a model cannot correctly interpret the vector; when the training pipeline uses normalization, statistics must match the data version. GR00T’s `stats.json` is not forced on every load path, but `modality.json` is a required interface for its LeRobot extensions.

Several public interfaces help illustrate the differences:

| Data / model | Interface in official examples | Notes |
|---|---|---|
| RT-X | 7D standard action: end-effector `x,y,z,roll,pitch,yaw` + gripper | Eases cross-robot mixing, but unified fields ≠ unified dynamics |
| LIBERO / GR00T examples | 8D state, 7D action, with primary and wrist views | Action is 3D translation, 3D rotation, and gripper |
| DROID / GR00T examples | 17D state/action: 9D EEF representation, 1D gripper, 7D joints | Saves external and wrist cameras; training may select field subsets |
| Octo default config | Max 7D action, 4-step action chunk, 2-frame observation history | Beyond action dim, horizon and observation history must be defined |
| GR-1 humanoid | Dual-arm, dual-hand, waist, neck joint fields; optional dual-arm EEF | There is no single fixed dimension for “humanoid robots” |

Sources: [Open X-Embodiment](https://robotics-transformer-x.github.io/) · [GR00T DROID modality](https://github.com/NVIDIA/Isaac-GR00T/blob/main/demo_data/droid_sample/meta/modality.json) · [GR00T LIBERO modality](https://github.com/NVIDIA/Isaac-GR00T/blob/main/demo_data/libero_demo/meta/modality.json) · [Octo](https://github.com/octo-models/octo) · [GR00T N1](https://arxiv.org/abs/2503.14734)

For whole-body robots, a safer expression is:

```text
total action dim = Σ (DoF of controlled part × action representation of that part) + discrete/continuous actuator fields
```

Whether fingers, legs, waist, and head enter the action depends on the task and controller. Some parts appear only as state inputs and are not outputs of the current policy.

### 3.3 Data formats: video, Parquet, metadata

GR00T/DreamGen use LeRobot-style data organization; GR00T also requires `meta/modality.json` beyond standard LeRobot to explain semantic intervals in concatenated vectors:

```text
dataset/
├── meta/
│   ├── info.json
│   ├── episodes.jsonl
│   ├── tasks.jsonl
│   ├── modality.json
│   └── stats.json
├── data/chunk-000/*.parquet
└── videos/chunk-000/*.mp4
```

| File | What it stores | Common failures |
|---|---|---|
| MP4 | High-dimensional image sequences | Wrong FPS, viewpoint, or first frame |
| Parquet | Per-timestep state, action, timestamp, and indices | Inconsistent action dim, length, or timestamps |
| `tasks.jsonl` | Language tasks and task indices | Missing text, misaligned task indices |
| `episodes.jsonl` | Episode IDs and lengths | Video and Parquet counts do not match |
| `modality.json` | Fields, dims, action grouping, embodiment mapping | Embodiment tag mismatch |
| `stats.json` | Normalization / denormalization statistics | Wrong generated action scale |

The basic time-alignment constraint: given a timestamp in Parquet, the dataloader can find the matching video frame, and the action window start/end belong to the same episode. A file existing does not mean the trajectory is valid.

Official format entry points: [GR00T data preparation](https://github.com/NVIDIA/Isaac-GR00T/blob/main/getting_started/data_preparation.md) · [LeRobot](https://github.com/huggingface/lerobot)

### 3.4 What each modality is for

- Vision learns “what the scene is” and “what interaction happened.”
- State learns “where the robot is now and in what pose it is moving.”
- Language learns “what task to complete.”
- Action learns “how to control.”
- Time information learns “the causal order of actions and changes.”
- Metadata lets one model distinguish action spaces and statistics across robots.

For a VLA, the objective is typically:

```text
(current vision, language, proprioceptive state, embodiment) -> future action chunk
```

For a world model, the objective is typically:

```text
(current vision, language or action condition) -> future vision
```

For an IDM, the objective is typically:

```text
(multi-timestep visual change, embodiment) -> action chunk or latent action
```

## 4. Taxonomy of embodied data synthesis methods

This document does not flatten by project name. It classifies by three questions: **where does the environment come from, where does action supervision come from, and what is the final product?** These questions determine whether data can be used directly for VLA training—not whether the imagery looks realistic enough.

### 4.1 First distinguish four easily confused layers

| Layer | Problem solved | Typical projects | Does it itself produce trainable actions? |
|---|---|---|---|
| Physics and sensor engines | Compute state evolution, contact, and camera output | MuJoCo, SAPIEN, Isaac Sim | Not necessarily; actions still need controllers, experts, or teleop |
| Scene and task generation | Generate assets, layouts, task definitions, and success criteria | LIBERO, RoboCasa365, GenSim2, Genie Sim | Not necessarily; task code ≠ successful trajectories |
| Trajectory generation | Let experts, planners, source demos, or policies execute in the environment | MimicGen, DexMimicGen, RoboTwin 2.0, InternDataEngine | Usually yes; actions and state come from the same rollout |
| Neural trajectories and world models | Generate future vision, latent actions, or action-conditioned outcomes | DreamGen, Cosmos action-conditioned, WAM | Depends on action source; video alone ≠ action supervision |

This split matters. Isaac Sim, SAPIEN, and MuJoCo are foundations, not complete solutions that automatically generate successful robot trajectories; LIBERO can programmatically generate tasks, but its public demos mainly come from human teleoperation; what truly determines action labels is expert controllers, planners, demonstration transforms, policy rollouts, IDM, or known real actions.

### 4.2 Method A: Simulated expert trajectories and demonstration recombination

**Typical systems**: MimicGen, DexMimicGen, RoboTwin 2.0, RoboCasa365, InternDataEngine; the underlying physics environment is usually MuJoCo, SAPIEN, or Isaac Sim.

**Basic scheme**:

```text
Few demonstrations / task code / planner
        ↓
Segment, transform coordinates, randomize scene and initial state
        ↓
Execute in the simulator, rather than only editing offline files
        ↓
Synchronously export RGB/depth/state/action/contact/success flags
        ↓
Success filtering, failure-trajectory routing, format conversion
```

MimicGen’s key is not “copying video,” but splitting source demos by subtask, transforming waypoint trajectories onto new object initial states, and re-executing in the simulator. The paper experiments generate 50K+ demos for 18 tasks from about 200 human demos; the current public repository data is 48K+ across 12 tasks—these are different accounting scopes and must not be mixed. DexMimicGen extends the same idea to dual-arm and multi-finger hands; the paper generates about 21K dual-arm dexterous demos from 60 source demos. [MimicGen paper](https://arxiv.org/abs/2310.17596) · [generation mechanism](https://mimicgen.github.io/docs/modules/datagen.html) · [DexMimicGen](https://arxiv.org/abs/2410.24185)

RoboTwin 2.0 further chains MLLM-generated task-level execution code, simulation-in-the-loop correction, dual-arm expert execution, and five-axis domain randomization; the current official repository provides 100K+ trajectories and LeRobot v2.1/v3 conversion. InternData-A1/InternDataEngine represent a more recent full-stack simulation data engine: the paper and official repository report 630K+ trajectories, 7,433 hours, and 4 embodiments, with planning, rendering, and storage decoupled. The latter’s scale and gains remain mainly author-reported; keep the boundary “independent reproduction still pending.” [RoboTwin 2.0](https://arxiv.org/abs/2506.18088) · [RoboTwin repository](https://github.com/RoboTwin-Platform/RoboTwin) · [InternData-A1](https://arxiv.org/abs/2511.16651) · [InternDataEngine](https://github.com/InternRobotics/InternDataEngine)

**Problems solved**: Obtain complete trajectories with state and actions at low cost; expand combinations of initial states, objects, scenes, language, and tasks.

**Strengths**: Actions, state, and timestamps are produced directly by the simulator; failure labels and contact state are easy to obtain; suitable for large-scale pretraining.

**Risks**: Visual domain, friction, soft bodies, and dexterous contact may not match the real world; demonstration recombination cannot naturally break through source skill primitives; experts and success criteria bias data toward “easy success” modes; pipelines trained on privileged simulator state may not reproduce in real deployment.

**Evaluation**: Whether action replay reproduces state and imagery, simulation task success rate, contact and joint constraints, randomization coverage, and real-task success when mixed with a small amount of real data.

**Directly trainable for VLA?**: Trajectory supervision is usually complete, but schema conversion, language labels, camera and action semantics, and the sim-to-real gap still need handling.

### 4.3 Method B: Programmatic or generative scenes, tasks, and assets

**Typical systems**: LIBERO, RoboCasa365, GenSim/GenSim2, RoboGen, Genie Sim 3.0.

This route first generates “world and tasks,” then calls planners, RL solvers, expert code, or teleoperation to produce actions:

```text
Natural language / task templates / asset library
        ↓
LLM/MLLM generates scene, task definition, success criteria, or execution code
        ↓
Simulator compilation and simulation-in-the-loop checks
        ↓
Planner / expert / policy executes and collects trajectories
        ↓
Success filtering, domain randomization, data export
```

RoboCasa365 currently covers 365 kitchen tasks, 2,500+ kitchens, and 3,200+ objects; the official repository’s data accounting is 600+ hours of human demos and 1,600+ hours of automated trajectories. GenSim2 uses multimodal/reasoning LLMs to generate simulation task code, then planning or RL solvers produce demonstrations; the key boundary is “the LLM generates tasks/code, not credible joint actions from text alone.” LIBERO is better as a programmatic task and distribution-shift benchmark than as an automatic action-trajectory generator. [RoboCasa](https://robocasa.ai/) · [GenSim2](https://arxiv.org/abs/2410.03645) · [LIBERO](https://arxiv.org/abs/2306.03310) · [RoboGen](https://arxiv.org/abs/2311.01455)

Genie Sim 3.0 combines 3D reconstruction, visual generation, natural-language scene configuration, automatic data programming, and VLM evaluation into a platform. Official reports currently cite 10K+ hours of synthetic data, 200+ mobile manipulation tasks, and 100K+ evaluation scenes; these are author-side figures for a fast-moving project—suitable as a frontier direction, not as industry-wide results. [Genie Sim 3.0](https://arxiv.org/abs/2601.02078) · [official repository](https://github.com/AgibotTech/genie_sim)

**Problems solved**: Manual environment building and task writing cannot keep up with model needs; coverage of tasks, objects, scenes, and language is insufficient.

**Strengths**: Raises the expansion unit from “collect one trajectory” to “generate a repeatedly collectible task”; can simultaneously generate success criteria and randomization configs.

**Risks**: Runnable code ≠ well-designed tasks; solver failures create task-selection bias; asset geometry, physics parameters, and success criteria may not match real goals.

**Directly trainable for VLA?**: Only after subsequent experts or policies successfully execute and synchronously export actions, state, vision, and time. Scene, task text, or rendered images alone are not enough.

### 4.4 Method C: Human video in robot learning

**Typical approaches**: Vid2Robot, Gen2Act, Dreamitate, GR00T N1/N1.5 latent action and FLARE; upstream video may come from Ego4D, Ego-Exo4D, EPIC-KITCHENS, HOI4D, Assembly-101, etc.

Human video has three different uses that must not all be called “convert to robot actions”:

1. Learn visual, task, and affordance representations without generating explicit actions.
2. Estimate hand/body motion, then map to the robot via retargeting or latent action.
3. Use human video or generated demonstration video as policy conditioning so the policy directly outputs robot actions.

Vid2Robot predicts actions from demonstration video and current robot observations; Gen2Act first generates human manipulation video in a new scene, then a video-conditioned policy executes; Dreamitate also treats generated task video as a visual plan. GR00T N1.5’s FLARE aligns future visual latents so action-free human video participates in representation learning, without forcing every clip into pseudo-labeled robot joint actions. [Vid2Robot](https://arxiv.org/abs/2403.12943) · [Gen2Act](https://arxiv.org/abs/2409.16283) · [Dreamitate](https://arxiv.org/abs/2406.16862) · [GR00T N1.5](https://research.nvidia.com/labs/gear/gr00t-n1_5/)

**Problems solved**: Insufficient task semantics, object affordances, and scene coverage.

**Strengths**: Large scale and scene coverage; rich human interaction priors; suitable for learning semantic and visual representations.

**Risks**: No explicit robot actions; human and robot kinematics differ; occlusion, camera motion, and video editing can break temporality.

**Evaluation**: Semantic recognition, object-interaction prediction, pose estimation error, retargeting executability, and task success after calibration with a small amount of real data.

**Directly trainable for VLA?**: Usually not as standard robot action supervision; usable for representation pretraining, video-conditioned policies, or as weak supervision with source tags after retargeting/IDM.

### 4.5 Method D: Action-free video world models and Neural Trajectories

**Typical approaches**: Text-to-video, first-frame-to-video, image-to-video paths such as Cosmos-Predict2, DreamGen/GR00T-Dreams, RoboDream.

**Basic scheme**:

```text
Scene first frame + language instruction
        ↓
Video world model
        ↓
Future video of the robot performing the task
        ↓
IDM / latent action / human annotation
        ↓
Training trajectory with pseudo-actions
```

**Problems solved**: Insufficient coverage of new scenes, backgrounds, objects, and visual futures.

**Strengths**: Can expand visual diversity; language can control task intent; no need to re-teleoperate every new scene.

**Risks**: Generated video may look visually plausible but physically unreal; action supervision needs extra recovery; long-horizon consistency, contact, and physical causality are hard to guarantee.

**Evaluation**: First-frame consistency, task-semantic consistency, temporal and physical plausibility, IDM confidence, action replayability, and downstream VLA gains.

**Directly trainable for VLA?**: MP4s cannot be treated directly as action trajectories; IDM, latent action, or other action-recovery steps are required, and pseudo-label provenance must be retained.

DreamGen’s important contribution is turning this chain into Neural Trajectories: first adapt the world model to the target robot video distribution, then generate new videos, then recover pseudo-actions via IDM/latent action for VLA training. Paper evaluation includes instruction following, physical consistency, human inspection, and final policy success—not only FID/FVD. [DreamGen](https://arxiv.org/abs/2505.12705) · [GR00T-Dreams](https://github.com/NVIDIA/GR00T-Dreams)

### 4.6 Method E: Action-conditioned video world models

**Typical approaches**: Cosmos-Predict2 action-conditioned checkpoint, plus the Bridge test/13 engineering run in this work.

**Basic scheme**:

```text
Real first frame + real action sequence
        ↓
action-conditioned Video2World
        ↓
Future video that follows the action condition
        ↓
Retain the original actions as supervision
```

Here actions are not filled in by IDM from generated video; they are real control conditions as model inputs. This addresses: when an action trajectory is known, generate more visual futures that match the control intent.

**Strengths**: Action supervision has a clear source; easier to preserve control intent than action-free video; suitable for building “action → visual consequence” world models.

**Risks**: Action following ≠ real physics; input actions, first frame, and embodiment must match strictly; a single sample cannot prove large-scale downstream gains.

**Evaluation**: Action-condition following, contact-event consistency, visual temporal consistency, sensitivity to action perturbations, difference vs. real trajectories, and VLA gains when training with the original actions.

**Directly trainable for VLA?**: Input-side real actions can be retained, but state, language, time, and embodiment metadata must be completed, and the output video must be verified to follow the actions. Actions as conditions ≠ physically correct generation.

This route has formed three distinct uses:

| Use | Representative projects | Focus |
|---|---|---|
| Visual counterfactual augmentation | Cosmos Predict2 Action-Conditioned, EnerVerse-AC | Given the same real actions, change scene, camera, or visual outcome |
| Neural policy evaluator | IRASim, iVideoGPT | Roll out policy actions in a world model to estimate success or failure |
| World-model platform loop | Genie Envisioner / GE-Sim | Connect video pretraining, action decoding, and action-conditioned simulation |

IRASim shows that training and evaluation sets must include both success and failure rollouts, otherwise models tend to generate only “optimistic success futures”; EnerVerse-AC further uses actions and camera parameters for multi-view generation. Their positioning is closer to neural simulators, not equivalent to already producing complete datasets ready for direct training. [IRASim](https://arxiv.org/abs/2406.14540) · [EnerVerse-AC](https://arxiv.org/abs/2505.09723) · [Genie Envisioner](https://arxiv.org/abs/2508.05635) · [iVideoGPT](https://arxiv.org/abs/2405.15223)

### 4.7 Method F: IDM, latent action, and action recovery

This route’s goal is to turn videos without robot actions into weak supervision, not to generate more imagery:

```text
Current frame + future frames / video clip
        ↓
IDM / latent-action encoder
        ↓
Robot actions, discrete latents, or continuous latents
        ↓
Confidence filtering, simulation replay, or downstream training
```

IDM outputs explicit actions for the target embodiment; latent action only expresses “what kind of change occurred” and may lack directly executable physical units. The former depends on real trajectories of the same embodiment; the latter is better for bringing heterogeneous video into pretraining. Both are pseudo-labels and must not be mixed with real control logs in the same field without recording provenance.

RoboCurate offers a 2026 quality-gate idea worth including: replay IDM actions in a simulator, then compare motion representations between generated and replayed video, filtering Neural Trajectories that look reasonable but have inconsistent action labels. This is closer to action verifiability than VLM physics scoring alone. [RoboCurate](https://arxiv.org/abs/2602.18742)

**Risks**: Viewpoint occlusion makes actions unidentifiable; different actions may produce similar video; coordinate frames, velocity scales, and gripper semantics may be wrong; long-horizon error accumulates.

**Evaluation**: With ground truth, check MAE/direction/scale; without ground truth, use simulation replay, action-perturbation sensitivity, temporal continuity, confidence calibration, and downstream policy success.

### 4.8 Method G: World-action models (WAM)

WAM’s goal is not to offline-build a dataset first, but to put video world-modeling capability into policy learning or inference:

| Family | Where the world model sits | What is sent to the robot | Local corresponding project |
|---|---|---|---|
| Training-time video auxiliary | Video loss shapes representations; inference mainly outputs actions | action chunk | FastWAM |
| Joint video-action autoregression | Video latents and actions roll together, maintaining causal state | action chunk, while updating world state | LingBot-VA |
| World-model feature-conditioned action | Intermediate video-model features feed an action decoder; RGB decoding optional | action chunk | Mimic-Video / World2Action |
| Unified video-action diffusion | Independent noise schedules for video and action; one model switches among policy, forward model, IDM | action, video, or both | UWM, UVA |
| World model post-trained as policy | Encode actions, future state, or value into world-model latents | action chunk / value | Cosmos Policy, DreamZero |

WAM and IDM point in opposite directions: IDM recovers past actions from observed visual change; WAM predicts future actions from current observations, and may also predict future vision or its latents. They can help select, expand, or validate data, but “a policy model is inferring” is not the same as “a new dataset has been synthesized and written to disk.” Local code and paper cross-checks: `$WORKSPACE/01_Research\WAM-Three-Projects-Pipeline\README.md`.

UWM, UVA, Cosmos Policy, and DreamZero show that 2025–2026 research is moving from “generate video first, then separately fill in actions” toward “jointly predict video, actions, state, and even value.” This is a clear trend, but it must not be written as if modular pipelines are already replaced: these projects are new; cross-hardware action semantics, long-horizon contact, failure calibration, and inference cost remain unsolved. [UWM](https://arxiv.org/abs/2504.02792) · [UVA](https://arxiv.org/abs/2503.00200) · [Cosmos Policy](https://arxiv.org/abs/2601.16163) · [DreamZero](https://arxiv.org/abs/2602.15922)

### 4.9 Method H: Hybrid data closed loop

Real engineering is more likely to use:

```text
Real data as distribution anchor
        +
Simulation for structured large-scale trajectories
        +
Trajectory recombination to expand task combinations
        +
World models to supplement visual futures and long-tail scenes
        +
IDM / action models to fill missing supervision
        ↓
Quality filtering
        ↓
VLA / WAM training
        ↓
Simulation and real deployment evaluation
        ↓
Failure samples flow back
```

The core is not to turn all data into one kind of data, but to retain each type’s supervision strength and source tags, and mix by use case.

### 4.10 Unified comparison matrix of frontier projects

| Project | Main inputs | Generated / used objects | Action supervision source | Can enter VLA directly? | Primary acceptance |
|---|---|---|---|---|---|
| MimicGen | Few demos with object poses | Transformed, stitched, re-executed sim trajectories | Expert actions from sim execution | Yes, needs schema conversion | replay, task success, contact |
| DexMimicGen | Few dual-arm / dexterous demos | Dual-arm multi-finger trajectories | Sim expert actions | Yes, needs DoF/coordinate adaptation | Dual-arm sync, finger contact, sim-to-real |
| RoboCasa365 | Kitchen assets, tasks, human demos, and automated experts | Scenes, tasks, human and automated trajectories | Human teleop + automated trajectory tools | Yes; official multi-policy / GR00T benchmarks | Long-horizon task success, OOD kitchens |
| GenSim2 | Multimodal task descriptions | Sim task code and demonstrations | planner / RL solver | Yes after successful execution | Code executability, solver success |
| RoboTwin 2.0 | Object library, MLLM task code | Dual-arm randomized trajectories | Sim experts | Convertible to LeRobot | Five-axis perturbation, gains when mixed with little real data |
| InternData-A1 | Skills, scenes, automatic scheduling | Multi-embodiment large-scale trajectories | Sim experts / planning execution | Data open; needs model-specific adaptation | Dedup, task success, real transfer |
| Human-video routes | Human / internet video | Representations, video plans, or retargeted actions | None, latent, or mapped actions | Usually not as real action supervision | Semantic transfer, mapping executability |
| DreamGen | First frame, language, adapted world model | Future video + Neural Trajectory | IDM / latent-action pseudo-labels | Mix after quality gates | Instruction, physics, action consistency, policy gain |
| Cosmos action-conditioned | First frame + known actions | Action-conditioned future video | Input-side real actions | Can retain original actions; contracts still need completion | action following, contact, counterfactual sensitivity |
| WAM | Current observations, state, language | Future actions and video/latent representations | Real or sim trajectory training | Policy path; does not naturally form a new dataset | Closed-loop success, latency, robustness |

### 4.11 Six-layer quality gates for generated data

| Layer | Question to answer | Pass example | Reject example |
|---|---|---|---|
| L0 Format contract | Are files, shapes, dtypes, episodes complete? | MP4, Parquet, meta counts match | Different video and table counts |
| L1 Control semantics | Are absolute/delta, EEF/joint, frames, rotation, gripper correct? | Field slices match the controller | 7D shape correct but rotation/gripper semantics inverted |
| L2 Time and replayability | Are vision, state, and action at the same moment and executable? | Replay reproduces similar state and contact | Timestamp misalignment; action leads/lags |
| L3 Physics and task | Does it follow instructions, contact, and dynamics? | Object moves with gripper after grasp and reaches goal | Penetration, floating, identity change, fake success |
| L4 Coverage, failure, and provenance | Long-tail and failure actions covered and traceable? | Layered scene/object/language/action/outcome stats; provenance kept | Heavy duplication, only easy-success modes, optimistic bias |
| L5 Downstream value | Does it improve real target tasks? | Mixed data shows stable gains on held-out and real rollouts | Loss drops but closed-loop success falls |

Minimum acceptance experiments should include `real only`, `synthetic only`, `real + synthetic`, before/after filtering, and different mix ratios; report mean, variance, and failure types. SIMPLER further shows that simulation evaluation itself needs calibration: beyond sim success, check pairwise sim/real correlation and whether model rankings agree. [SIMPLER](https://arxiv.org/abs/2405.05941)

For action-conditioned world models, dedicated `action following` tests are also needed: fix the first frame, systematically change action direction, magnitude, gripper open/close, and failure actions, and observe whether the video responds accordingly rather than “always succeeding.” DreamGen Bench, EWMBench, and MiraBench respectively bring instruction/physics consistency, motion correctness, and action following / optimistic bias into evaluation; their shared conclusion is that visual quality cannot replace action-causal evaluation. [DreamGen](https://arxiv.org/abs/2505.12705) · [EWMBench](https://arxiv.org/abs/2505.09694) · [MiraBench](https://arxiv.org/abs/2605.29360)

## 5. Mainstream approaches and future development

### 5.1 Current mainstream judgment

The more realistic mainstream today is not “let one generative model replace all collection,” but a combination route:

1. Use a small amount of real data to establish visual, action, and embodiment distribution anchors.
2. Use simulation or trajectory recombination for large-scale, structured, action-labeled trajectories.
3. Use world models to supplement visual scenes, task long tails, and action consequences.
4. For action-missing data, use latent action, IDM, or retargeting.
5. Use quality gates and downstream training results to filter synthetic data.

GR00T N1’s data pyramid is a direct example of this judgment: the bottom layer is large-scale human/internet video; the middle is simulation trajectories and Neural Trajectories; the top is fewer but most control-semantically reliable real robot trajectories. Open X-Embodiment, DROID, and LeRobot show that cross-source standardization itself is prerequisite infrastructure for synthetic data entering VLAs—not documentation work after synthesis is done. [GR00T N1](https://arxiv.org/abs/2503.14734) · [Open X-Embodiment](https://robotics-transformer-x.github.io/) · [DROID](https://droid-dataset.github.io/) · [LeRobot](https://github.com/huggingface/lerobot)

Simplified comparison:

| Method | Scale | Action trust | Visual realism | Main use |
|---|---:|---:|---:|---|
| Real trajectories | Low | High | High | Distribution anchor, final verification |
| Simulation trajectories | High | High (in sim) | Medium | Large-scale structured training |
| Trajectory recombination | Medium | High | High | Expand task combinations |
| Human video | Very high | Low / none | High | Semantic and visual pretraining |
| Action-free world models | High | Low | Medium to high | Visual coverage; needs action recovery |
| Action-conditioned world models | Medium to high | High (input side) | Medium to high | Modeling action consequences |
| Action generative models | Medium | Depends on training data | Depends on conditioning | Policy and action completion |

Two counterexamples should be retained to avoid concluding “more data is always better”:

- The LIBERO paper notes that naive supervised pretraining can hurt subsequent lifelong learning, showing that data distribution and training method matter more than sample count.
- Generated video, IDM pseudo-actions, and falling training loss are only intermediate results; without `real only / synthetic only / mixed` closed-loop rollouts, policy gains cannot be claimed.

Current maturity can therefore be summarized as: **simulated expert trajectories remain the scalable backbone of directly trainable data; world models are becoming an important increment for visual coverage, counterfactual generation, and policy representations; real data still provides physical calibration and final acceptance.**

### 5.2 Possible future directions

The following are direction judgments based on 2024–2026 project evolution, not industry facts already widely deployed:

1. **From generating futures to verifying action causality.** Action-conditioned world models will be used for action perturbation, counterfactual comparison, and planning, but action following must be tested separately and cannot be replaced by video quality.
2. **From VLM visual scoring to action-verified quality gates.** Methods like RoboCurate replay IDM actions into simulation and check visual motion; evaluation shifts from “does it look right” to “can the action explain and reproduce.”
3. **From hand-written tasks to generative data engines.** RoboTwin 2.0, InternDataEngine, and Genie Sim 3.0 chain task code, assets, physics execution, scheduling, filtering, and evaluation into full stacks, but strong scale and sim-to-real claims for new projects still need third-party reproduction.
4. **From unified length to cross-embodiment semantic mapping.** Fixed 7D or zero-padding only solves tensor interfaces; the future needs explicit recording of coordinate frames, control modes, kinematics, and controllable parts, or learnable verifiable embodiment adapters.
5. **From static mixing to active data closed loops.** VLA failure types reverse-drive new scenes, action perturbations, and hard-sample generation, then acceptance via safety rules and real rollouts.
6. **From anonymous merging to provenance-aware sampling.** Real, simulation, IDM pseudo-labels, latent action, and action-conditioned video should retain independent sources, confidence, and versions, with stratified sampling rather than indiscriminate concatenation.
7. **From pixel world models to WAM.** Video loss, world latents, or intermediate features will more directly participate in action prediction; final value is still decided by closed-loop control success, latency, and safety.

### 5.3 Method selection guidance

| Goal | Preferred route | Reason | Required verification |
|---|---|---|---|
| Quickly obtain many executable actions | Sim experts / demo recombination | State, action, and vision share one source | sim-to-real, real-mix ablations |
| Expand task and environment combinations | Task/scene/code generation + solver | Expands repeatedly collectible tasks | Code success rate, task reasonableness, expert bias |
| Use internet or human video | Representation learning, latent action, video-conditioned policy | Avoid inventing real robot actions | retarget/replay or real closed-loop success |
| Expand visual long tails | Action-free world model + IDM/filtering | Flexible for new scenes and language control | Pseudo-action confidence, physics, downstream gains |
| Keep real actions while changing future vision | action-conditioned world model | Action provenance is clear | action following, state completion, counterfactual sensitivity |
| Directly improve policy modeling of the future | WAM | World representations enter action prediction | Benchmarks and real rollouts, inference latency |

## 6. Engineering cases: DreamGen/GR00T and Cosmos action-conditioned Bridge

### 6.1 Case 1: DreamGen + IDM + GR00T

DreamGen’s core chain is:

```text
Post-train Cosmos on a small amount of robot video
        ↓
First frame + language instruction → future video
        ↓
Split views by embodiment and organize LeRobot skeleton
        ↓
IDM recovers action pseudo-labels from visual change
        ↓
Video + language + state + IDM actions
        ↓
Fine-tune GR00T N1
```

Where:

- Cosmos handles the visual future of “what happened.”
- IDM infers “what the robot did” from visual change.
- LeRobot unifies video, actions, state, language, and metadata.
- GR00T N1 learns these trajectories into a cross-embodiment action policy.

The key boundary of this route: IDM actions are pseudo-labels; their source is neither Cosmos’s native output nor real control logs corresponding to the generated video.

### 6.2 Case 2: Cosmos action-conditioned Bridge

This work used the “real actions + first frame → future video” route:

```text
Bridge test/13 first frame
        +
Real action sequence from Bridge annotation
        ↓
Cosmos-Predict2-2B-Sample-Action-Conditioned
        ↓
Future visual video
```

Run conditions:

- Model: `nvidia/Cosmos-Predict2-2B-Sample-Action-Conditioned`
- Base tokenizer: `nvidia/Cosmos-Predict2-2B-Video2World/tokenizer/*`
- Hardware: 2× NVIDIA A100 80GB
- Inference: official `examples/video2world_action.py`
- Inputs: Bridge test/13 `rgb.mp4` and `13.json`
- Parameters: `num_conditional_frames=1`, `guidance=0`, `seed=0`

Measured results:

| Item | Result |
|---|---|
| Input video | 24 frames, 640×480, 3 FPS |
| Output video | 13 frames, 640×480, 4 FPS |
| Output file | `bridge_test_13_official.mp4` |
| Action source | Bridge annotation, real action conditions |
| Passed through IDM? | No |
| GR00T downstream training verified? | No |
| Verification scope | Bridge test/13 single sample |

Result asset directory:

`$WORKSPACE/01_Research\Assets\DreamGen-GR00T-WAM-Report\page29_action_conditioned_bridge`

Contents include:

- `bridge_test_13_input.mp4`
- `bridge_test_13_official.mp4`
- `bridge_test_13_first_frame.png`
- `bridge_test_13_action_curve.png`
- `bridge_test_13_keyframes_contact_sheet.png`
- `bridge_test_13_annotation.json`
- `metrics.txt`

### 6.3 Engineering issues exposed by the run

This flow also verified engineering risks in data synthesis systems:

1. The action-conditioned checkpoint depends on the base Video2World tokenizer; downloading only the post-trained DiT is not enough.
2. The official example once still forced loading Reason1 when `--disable_prompt_refiner` was set; this was fixed so loading follows the flag.
3. Missing `ffmpeg` in the container can cause failure when reading video after the model has already loaded.
4. When the example pipeline builds input from the first frame, it must pad to the 13-frame window required by the action-conditioned config, or temporal sampling length errors trigger.
5. Windows PowerShell redirection with Chinese paths once caused automatic sync failure; this was changed to derive the workspace path from the script location.

These are not paper conclusions, but they show that before “model inference succeeds” there are still engineering gates around checkpoints, media codecs, frame length, paths, and data contracts.

### 6.4 What this case proved and what it did not

**Proven:**

- The official action-conditioned model can load and run inference on dual A100s.
- Real Bridge actions can condition the model to generate non-empty future video.
- Output video and the action-conditioned chain can be packaged as presentable experiment assets.

**Not yet proven:**

- Every contact event in the generated video matches real physics.
- Output video can directly replace real control logs.
- Large-scale generated data necessarily improves GR00T or WAM downstream success rates.
- Bridge’s 7D interface can transfer unmodified to GR1, FastWAM, LingBot-VA, or Mimic-Video.

## 7. Conclusions

1. The core object of embodied data synthesis is interaction episodes with control semantics, time, and embodiment constraints—not isolated images or videos.
2. “Environment generation, task generation, trajectory generation, video generation, action recovery” are five different stages; only when the five data contracts are complete and synchronized does the result approach a trainable trajectory.
3. Simulated expert trajectories remain the backbone for low-cost expansion of reliable action supervision; demonstration recombination, task-code generation, and domain randomization are among the more mature engineering directions.
4. Human video and action-free world models are better at filling semantic, visual, and scene coverage; IDM/latent action can add weak supervision but must not masquerade as real actions.
5. Action-conditioned world models retain input-side real actions and reduce opaque label provenance; they still need action-following, contact physics, and downstream-gain verification.
6. WAM puts world-modeling capability into policy training or inference, representing gradual convergence of “generating data” and “learning control,” but final outputs must still accept closed-loop success and safety evaluation.
7. The most reliable engineering route today is: **real data anchors the distribution; simulation scales complete trajectories; generative models fill coverage; provenance-aware quality gates filter; real rollouts make the final call.**

## Appendix A: Follow-on research plan

### Phase 1: Continue covering modalities and embodiments not yet addressed

- Separately survey collection and synthesis of touch, force/torque, and audio; current public mainlines remain vision-centric manipulation.
- Separately survey legged locomotion and whole-body control data; avoid extrapolating locomotion from manipulation schemas.
- Cross-check which 2025–2026 project data subsets, licenses, and versions are actually open; keep distinguishing full paper experiments from public releases.

### Phase 2: Build unified evaluation experiments

- Compare real, simulation, action-free video, and action-conditioned video on the same task.
- Check first-frame consistency, action following, contact events, temporal alignment, and action executability.
- Using the same GR00T/WAM config, compare validation sets and task success before vs. after adding synthetic data.

### Phase 3: Verify downstream value

- First run single-embodiment, small-scale smoke tests.
- Then ablate mix ratios of real and synthetic data.
- Finally measure cross-scene, cross-object, cross-embodiment, and real-deployment transfer.

### Phase 4: Form a formal report

Suggested page order for a formal report:

1. Problem definition and core conclusions
2. Industry-chain position
3. Embodied data and action-dimension primer
4. Method taxonomy and unified comparison matrix
5. Evaluation criteria and quality gates
6. Mainstream routes and future trends
7. DreamGen/GR00T case
8. Cosmos action-conditioned Bridge engineering run
9. Interface implications for WAM
10. Summary and next experiments

The main result should not be “number of videos generated,” but “data-contract completeness, supervision source, action following, and downstream control gains.”

## Appendix B: Index of main official sources

### Data contracts and VLA consumers

- [GR00T N1 paper](https://arxiv.org/abs/2503.14734)
- [Isaac-GR00T data preparation](https://github.com/NVIDIA/Isaac-GR00T/blob/main/getting_started/data_preparation.md)
- [LeRobot](https://github.com/huggingface/lerobot)
- [Open X-Embodiment / RT-X](https://robotics-transformer-x.github.io/)
- [DROID](https://droid-dataset.github.io/)
- [Octo](https://arxiv.org/abs/2405.12213)
- [OpenVLA](https://arxiv.org/abs/2406.09246)

### Simulation, tasks, and trajectory generation

- [MimicGen](https://arxiv.org/abs/2310.17596) · [code](https://github.com/NVlabs/mimicgen)
- [DexMimicGen](https://arxiv.org/abs/2410.24185)
- [RoboCasa365](https://robocasa.ai/) · [code](https://github.com/robocasa/robocasa)
- [LIBERO](https://arxiv.org/abs/2306.03310) · [code](https://github.com/Lifelong-Robot-Learning/LIBERO)
- [GenSim](https://arxiv.org/abs/2310.01361) · [GenSim2](https://arxiv.org/abs/2410.03645)
- [RoboGen](https://arxiv.org/abs/2311.01455)
- [RoboTwin 2.0](https://arxiv.org/abs/2506.18088) · [code](https://github.com/RoboTwin-Platform/RoboTwin)
- [InternData-A1](https://arxiv.org/abs/2511.16651) · [InternDataEngine](https://github.com/InternRobotics/InternDataEngine)
- [Genie Sim 3.0](https://arxiv.org/abs/2601.02078) · [code](https://github.com/AgibotTech/genie_sim)
- [Isaac Sim](https://developer.nvidia.com/isaac/sim) · [ManiSkill](https://github.com/haosulab/ManiSkill) · [SAPIEN](https://github.com/haosulab/SAPIEN) · [MuJoCo](https://github.com/google-deepmind/mujoco)

### Video, world models, action recovery, and evaluation

- [DreamGen](https://arxiv.org/abs/2505.12705) · [GR00T-Dreams](https://github.com/NVIDIA/GR00T-Dreams)
- [Cosmos-Predict2](https://github.com/nvidia-cosmos/cosmos-predict2)
- [IRASim](https://arxiv.org/abs/2406.14540) · [EnerVerse-AC](https://arxiv.org/abs/2505.09723) · [Genie Envisioner](https://arxiv.org/abs/2508.05635)
- [UWM](https://arxiv.org/abs/2504.02792) · [UVA](https://arxiv.org/abs/2503.00200) · [Cosmos Policy](https://arxiv.org/abs/2601.16163) · [DreamZero](https://arxiv.org/abs/2602.15922)
- [Vid2Robot](https://arxiv.org/abs/2403.12943) · [Gen2Act](https://arxiv.org/abs/2409.16283) · [Dreamitate](https://arxiv.org/abs/2406.16862)
- [GR00T N1.5 / FLARE](https://research.nvidia.com/labs/gear/gr00t-n1_5/)
- [RoboCurate](https://arxiv.org/abs/2602.18742)
- [SIMPLER](https://arxiv.org/abs/2405.05941) · [EWMBench](https://arxiv.org/abs/2505.09694) · [MiraBench](https://arxiv.org/abs/2605.29360)

### Local engineering runs and code evidence

- `$WORKSPACE/04_Projects\GR00T-Dreams\README.md`
- `$WORKSPACE/04_Projects\GR00T-Dreams\cosmos-predict2\documentations\post-training_video2world_action.md`
- `$WORKSPACE/04_Projects\Isaac-GR00T\getting_started\data_preparation.md`
- `$WORKSPACE/01_Research\WAM-Three-Projects-Pipeline\README.md`
- `$WORKSPACE/01_Research\Assets\DreamGen-GR00T-WAM-Report\page29_action_conditioned_bridge`

> Access and cross-check date: 2026-08-26. For 2025–2026 new projects’ scale and gains, the body text treats them as “paper/project-side reports”; results without independent reproduction are not industry-wide conclusions.
