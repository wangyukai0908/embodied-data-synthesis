# Embodied Data Synthesis Methods · Engineering Casebook

> **Repository**: [github.com/wangyukai0908/embodied-data-synthesis](https://github.com/wangyukai0908/embodied-data-synthesis)  
> **Main narrative (prose + figures)**: [docs/embodied-data-synthesis-methods.md](docs/embodied-data-synthesis-methods.md)  
> **Full presentation source (44-slide final content)**: [docs/presentation-source.md](docs/presentation-source.md)  
> **Research survey**: [docs/research-survey.md](docs/research-survey.md)  
> **Method comparison**: [docs/method-comparison.md](docs/method-comparison.md) · **IDM/WAM interfaces**: [docs/idm-wam-interface.md](docs/idm-wam-interface.md)  
> **Experiment handoff**: [docs/experiment-handoff.md](docs/experiment-handoff.md) · **Deployment notes**: [docs/vla-wam-deployment.md](docs/vla-wam-deployment.md)  
> **Upload audit**: [docs/upload-audit.md](docs/upload-audit.md)  
> **Large artifacts (video / LeRobot / metrics)**: [HF Dataset target](https://huggingface.co/datasets/wangyukai0908/embodied-data-synthesis-artifacts) (upload status needs credentialed reconciliation; see [docs/HF_UPLOAD.md](docs/HF_UPLOAD.md))

---

## Project positioning

This repository is **not** another upstream-model monorepo. It is a **reviewable research / engineering casebook**:

| This repository is | This repository is not |
|---|---|
| Content source + runnable orchestration for the company report *Embodied Data Synthesis Methods* | A full mirror of NVIDIA / Cosmos / GR00T upstream trees |
| Parameterized scripts, patches, evidence boundaries, and inventories for two exercised routes | A Git host for weights, the full 126-video set, or 150 GB checkpoints |
| An argument that synthesis targets **trajectory contracts**, not piled video | A claim that policy success or real-robot generalization already improved |

**One-line claim (aligned with the final deck):**  
Embodied data synthesis is not simply increasing video count. It fills coverage, supervision, and cost gaps around five data contracts — **vision, state, language, action, time** — and is accepted through downstream VLA / WAM control effects.

**Two validated engineering routes:**

1. **DreamGen (action-free video) → IDM pseudo-actions → LeRobot → GR00T finetune**  
2. **Cosmos action-conditioned: real Bridge actions → future video** (no IDM)

---

## Resources

| Resource | Location | Status |
|---|---|---|
| Code and docs | https://github.com/wangyukai0908/embodied-data-synthesis | Pushed |
| Large-file Dataset (target) | https://huggingface.co/datasets/wangyukai0908/embodied-data-synthesis-artifacts | Bridge `test/13`, 126 MP4, `.data_idm`, `trainer_state.json`; configure an HF token remotely, run the upload script, and reconcile |
| Private model repo (pending upload) | `HF_MODEL_REPO` (default `wangyukai0908/embodied-data-synthesis-checkpoints`) | GR00T 20k training tree and licensed model files via `scripts/upload_remote_artifacts.sh` |
| Main narrative | [`docs/embodied-data-synthesis-methods.md`](docs/embodied-data-synthesis-methods.md) | Figures under `docs/assets/` |
| Slide-by-slide source | [`docs/presentation-source.md`](docs/presentation-source.md) | PPTX binaries stay out of Git |
| Flowcharts | [`evidence/flowcharts/`](evidence/flowcharts/) | Mermaid + PNG |

### Official weights / upstream code (on the server; not hosted here)

Pull large checkpoints from official sources; do not re-upload them into this Dataset:

| Use | Official location |
|---|---|
| IDM (GR1) weights | https://huggingface.co/seonghyeonye/IDM_gr1 |
| GR00T N1-2B base | https://huggingface.co/nvidia/GR00T-N1-2B |
| Cosmos action-conditioned 2B | https://huggingface.co/nvidia/Cosmos-Predict2-2B-Sample-Action-Conditioned |
| Cosmos Video2World tokenizer | https://huggingface.co/nvidia/Cosmos-Predict2-2B-Video2World |
| DreamGen / IDM / GR00T orchestration | https://github.com/NVIDIA/GR00T-Dreams (pin `ec3881d44545016871997f8e17dd15f1d792e91d`) |
| Cosmos Predict2 | https://github.com/nvidia-cosmos/cosmos-predict2 (pin `661da4774b0ca41d082a0ecbeb47550bcf07e03f`) |

Case artifacts (126 videos, `.data_idm`, Bridge smoke sample) belong on the HF Dataset. The upload script defaults GR00T 20k training trees and other weights to a private Model repo; third-party weights upload only when licenses are confirmed and `HF_ALLOW_THIRD_PARTY_WEIGHTS=1` is set explicitly. Caches are never uploaded by default.

---

## Narrative

## Part 1: Problem definition and industry-chain position

Real robot data is constrained by collection cost, device count, operator experience, and safety. A task may be recorded repeatedly in a few rooms, on a few objects, and on a single embodiment, yet still miss long-tail objects, occlusions, lighting changes, rare failures, and cross-robot morphologies. Synthesis does not replace real data; it expands the control structure in real data onto a broader distribution.

### What we synthesize is trainable trajectories

A video only shows that “the pixels changed.” It does not automatically say what action the robot executed. A trainable embodied trajectory must satisfy five contracts: vision, state, language, action, and time. Vision describes environment and interaction; state describes the embodiment; language describes task intent; action defines control quantities the policy must emit; time binds every modality to the same episode and control frequency.

![GR00T data sources](docs/assets/pkg_image8.png)
![GR00T data mixing](docs/assets/pkg_image9.png)

Real data remains the physical and control-distribution anchor, but collection, labeling, and reproduction are expensive. Synthetic data is suited to targeted scale, variation, and long-tail coverage, yet must pass action consistency, field completeness, and downstream training gates. Only accepted synthetic trajectories deserve a place in a VLA training set.

### Data synthesis sits mid-chain

The industry chain is a closed loop: robots and sensors produce raw observations; teleoperation or planners produce demonstrations; data engineering cleans, formats, and aggregates statistics; synthesis expands coverage; then VLA or world-model training runs, followed by simulation and real-robot validation. Failures feed new collection and synthesis. Synthesis sits between data engineering and model training, but evaluation criteria come from final deployment — not from the generator alone.

GR00T treats real-world data, synthetic data, human video, and Neural Trajectories as distinct sources. They are not naturally compatible in action supervision, embodiment, coordinate frames, or schema. Synthesis must bring expanded coverage back under a unified data contract instead of stacking samples.

## Part 2: A trainable embodied trajectory

Embodied data is not “an MP4.” It is a time-aligned multimodal record. Vision may include RGB, depth, segmentation, point clouds, and multiple views. State may include joint positions, velocities, torques, end-effector poses, gripper, base, and human proprioception. Language includes task instructions, step descriptions, and goal states. Actions may be joint, end-effector, gripper, whole-body, or mobile-base control. Time fields include frame index, timestamp, episode, sampling rate, and action chunks.

Action meaning differs across robots. A single arm is often end-effector 6D pose plus gripper, or per-joint position/velocity/torque. Dual arms need left/right representations kept in sync. Mobile manipulation adds base linear and angular velocity. Humanoids must describe arms, torso, head, legs, and fingers at high dimensionality. Coordinate frames, control frequency, normalization statistics, and embodiment tags must be stored together; otherwise the same numeric value can mean entirely different controls on different embodiments.

### How file formats carry trajectories

In the LeRobot layout, MP4 stores observation frames, Parquet stores state, action, and time indices, and metadata defines tasks, embodiment, field maps, camera info, and normalization statistics. Together they form an episode a DataLoader can read. Missing any part can leave training with images only, or make predicted actions impossible to map back to a real control interface.

![LeRobot file layout](docs/assets/pkg_image10.png)

## Part 3: Method taxonomy

Compare methods along three axes: real vs simulated environment; whether the generated object is imagery, trajectories, or action labels; and whether action supervision comes from real control, planners, retargeting estimates, or model pseudo-labels. That avoids mistaking photorealistic video for directly trainable policy data.

![Method taxonomy](docs/assets/pkg_image11.png)
![Trainability ladder](docs/assets/pkg_image12.png)

### Simulation and programmatic generation

Isaac Lab, MuJoCo, SAPIEN, RoboCasa, LIBERO, and RoboSuite can start from environment, task, and robot configs, then roll out scripts, planners, or expert policies to produce vision, state, and action together. Domain randomization scales scenes quickly, and action supervision is naturally consistent with simulator state. Main risks are the sim2real gap, contact modeling, and visual realism. Acceptance should look at task success, collision rate, action executability, and real-robot transfer.

![Simulation and expert rollout](docs/assets/pkg_image13.png)

### Real-trajectory recombination and demonstration augmentation

MimicGen splits a real or simulated demonstration into reusable subtasks, then transforms, concatenates, and replays them in new scenes using object-relative poses. The output remains a full trajectory with state and action; supervision comes from retargeting the original demonstration, so it can usually enter a VLA directly. Replay failures, collisions, penetrations, or temporal breaks must be filtered; coverage is limited by the original demonstrations and retargeting quality.

![MimicGen demonstration retargeting](docs/assets/pkg_image14.png)

### Human and internet video to embodied data

These methods estimate pose, track objects, and infer 3D/contact from human or internet video, then produce robot candidate trajectories via retargeting, optimization, and language step completion. They can yield far broader task and scene coverage than robot logs, but occlusion creates pose ambiguity and human action spaces are not equivalent to robot control spaces. Candidates must be replayed in simulation or on hardware to check collision, reachability, contact, and task outcome.

### Action-free video world models

Models such as DreamGen answer “what might happen next” from text and a first frame. Inputs are usually task text, a first frame, and an initial scene; outputs are visual futures without joint actions. They are useful for visual variation and long-tail environments, but lack action supervision. For VLA use, an IDM or other inverse-dynamics model must recover pseudo-labels from video. Generated video alone is not a complete robot trajectory.

### Action-conditioned video world models

Action-conditioned models answer “what will we see after executing this action sequence.” Inputs are a first frame and real or planned actions; an Action Conditioner injects actions into Cosmos Predict2 and emits future video. Action supervision comes from an external control sequence, not from guessing actions out of pixels. Evaluation focuses on action following, object motion, contact, and long-horizon consistency. Control intent is preserved, but the video must still be checked for faithful reflection of the actions.

![Action-conditioned model](docs/assets/pkg_image15.png)

## Part 4: Engineering validation from generated video to VLA

### DreamGen: IDM turns visual change back into action

The DreamGen route generates video from a first frame and task instruction. IDM then consumes multi-timestep visual conditions and embodiment information to predict a 16-step action chunk. Post-processing includes denormalization, field recovery, and sliding-window averaging before writing actions back into a LeRobot episode. These actions are model pseudo-labels, not real control logs, so embodiment fit, action ranges, smoothness, and action–vision consistency need separate checks.

![IDM mechanism](docs/assets/pkg_image16.png)
![Action chunk prediction](docs/assets/pkg_image17.png)
![DreamGen components](docs/assets/pkg_image18.png)

The engineering loop is: first frame + instruction → Cosmos/DreamGen video → IDM pseudo-actions → LeRobot trajectories → GR00T load and finetune. All five contracts must reach the training loader; adding videos alone does not prove data value.

### GR00T: how a VLA consumes trajectories

GR00T N1 encodes vision and language as task semantics, uses state and embodiment tags as constraints on action semantics, and emits executable action chunks from an action head. Training samples need strict correspondence among observation, language, state, action, and time. At inference the model rolls action chunks from current observations and keeps receiving new observations.

![GR00T model structure](docs/assets/pkg_image19.png)
![GR00T action head](docs/assets/pkg_image20.png)

GR00T’s data layer can mix real robot trajectories, simulation trajectories, human video, and Neural Trajectories, but supervision strength differs by source. Real trajectories calibrate the control distribution; simulation provides structured scale; generated video expands visual coverage. Final evaluation still needs rollout success, robustness, and generalization — not loss or image quality alone.

### DreamGen engineering evidence

The current pipeline already connects “video generation → action recovery → trajectory packaging → VLA finetune”: `.data_idm` enters DataConfig and DataLoader, then GR00T-N1-2B reads it. The verified boundary is format conversion, training load, and gradient updates. It does not yet prove synthetic trajectories beat real or simulated data, and a single-task result must not be extrapolated to overall quality.

![DreamGen code and data structures](docs/assets/pkg_image21.png)
![DreamGen run results](docs/assets/pkg_image22.png)
![DreamGen trajectory outputs](docs/assets/pkg_image23.png)
![Generated-video keyframes](docs/assets/pkg_image24.png)
![Generated-sample comparison](docs/assets/pkg_image25.png)

In the recorded run, the text-conditioned route produced 126 videos and matching IDM episodes; GR00T training reached 20k steps, showing the data loads, gradients update, and training continues. Follow-up work must add matched-baseline rollouts, task success, robustness, and cross-scene generalization. Loss decrease is not control gain.

### Cosmos action-conditioned Bridge

The second route uses Bridge `test/13` first frames and real action sequences with `Cosmos-Predict2-2B-Sample-Action-Conditioned` to generate future video. The base tokenizer is `Cosmos-Predict2-2B-Video2World`. Actions come from real annotations and do not pass through IDM. Dual A100s already ran the official inference path.

![Bridge input and action conditioning](docs/assets/pkg_image26.png)
![Bridge action curves](docs/assets/pkg_image27.png)
![Bridge keyframes](docs/assets/pkg_image28.png)
![Bridge video comparison](docs/assets/pkg_image29.png)

This sample uses 24 frames at 640×480 and 3 FPS in, and 13 frames at 640×480 and 4 FPS out. The case proves that the “video generation under real action conditions” interface runs. It does not prove overall dataset quality, nor GR00T, WAM, or real-robot success gains. Presentations should show first frame, action curves, generated keyframes, and original/generated video side by side.

### WAM: how action prediction differs from IDM

IDM goes “future vision → action”: it restores pseudo-supervision for videos without action labels. WAM goes “current vision or world representation → action”: it decodes video representations into control outputs. FastWAM emphasizes video representations in training and direct actions at inference. LingBot-VA jointly uses vision, language, and state, with interface risk concentrated in state fields and embodiment tags. Mimic-Video decodes Cosmos features into actions. All three require checking frame counts, feature layers, action windows, statistics, and embodiment schema before deciding whether DreamGen trajectories can plug in.

![FastWAM, LingBot-VA, Mimic-Video comparison](docs/assets/pkg_image30.png)
![WAM action interface](docs/assets/pkg_image31.png)
![WAM feature-to-action decoding](docs/assets/pkg_image32.png)

WAM can be a potential consumer of synthetic data, but “can read the data” and “benefits from synthetic data” are different claims. The minimum validation order is: load schema → align I/O dimensions → check action error → simulation or real-robot rollout → compare against a real-data baseline.

## Method choice and quality gates

| Method | Action supervision source | Directly trainable for VLA | Main value | Main risk |
| ----------------- | ---------------------- | -------------- | ---------------- | ---------------------- |
| Simulation / expert rollout | Simulator or controller | Yes | Scale and structured actions | sim2real gap |
| MimicGen | Demonstration retargeting | Yes | Task composition | Replay failure; limited composition space |
| Human video | Pose estimation and retargeting | Conditional | Scene coverage | Control spaces not equivalent |
| Action-free world model | None; needs IDM | No | Visual futures | Pseudo-action quality |
| Action-conditioned world model | Real or planned actions | Conditional | Action–vision alignment | Physical consistency |
| IDM | Model pseudo-labels | Conditional | Restore action supervision | Error accumulation |
| WAM | Trajectory supervision | Yes | Direct action prediction | Interface and embodiment dependence |

Synthetic data should pass at least six gates: files and decoding, visual consistency, temporal alignment, legal action/state values, training load, and policy success. Readable files, complete frames, coherent object motion, aligned frame/timestamp/episode fields, in-range actions without NaNs, and a loadable DataLoader only show that data is usable. True effectiveness still depends on rollout success, robustness, and generalization.

## Mainstream route and summary

The mainstream is not a single model. It is “real trajectories as anchor + simulation for structure and scale + world models for vision and long-tail + automatic quality gates + downstream closed loop.” Future focus will shift toward action-conditioned world models, digital twins, cross-embodiment schemas, failure-driven generation, and VLA-driven requests for new collection and synthesis. Evaluation will move from visual similarity to downstream control success.

Core conclusions: what we synthesize is verifiable embodied trajectories, not merely video; a complete trajectory must satisfy the vision, state, language, action, and time contracts; method differences start from generated object and action-supervision source, not visual realism; the most reliable engineering route mixes real anchors, simulation structure, and world-model vision; final acceptance should look at rollout success, robustness, and generalization — not loss or video aesthetics alone.

---

## Hands-on tutorials

### Shared setup

```bash
git clone https://github.com/wangyukai0908/embodied-data-synthesis.git
cd embodied-data-synthesis

# Linux, or Windows Git Bash / WSL
bash scripts/qa.sh
```

Passing means private-path scan, manifests, fixtures, metrics, and both **dry-runs** are healthy.

Upstream (clone only when you actually run on GPU):

| Use | Repository | Revision |
|---|---|---|
| DreamGen / IDM / GR00T scripts | [NVIDIA GR00T-Dreams](https://github.com/NVIDIA/GR00T-Dreams) | `ec3881d44545016871997f8e17dd15f1d792e91d` |
| Cosmos action-conditioned inference | GR00T-Dreams `cosmos-predict2` or official cosmos-predict2 | `661da4774b0ca41d082a0ecbeb47550bcf07e03f` |

```bash
cd "$UPSTREAM_COSMOS"   # cosmos-predict2 root
git checkout 661da4774b0ca41d082a0ecbeb47550bcf07e03f
git apply /path/to/embodied-data-synthesis/patches/cosmos-predict2/*.patch
# See patches/cosmos-predict2/APPLY.md
```

Prepare environment variables (use your own paths — **do not** hard-code someone else’s server paths):

```bash
export DATA_ROOT=...          # EVAL-175 or HF download dir
export CHECKPOINT_ROOT=...    # IDM / Cosmos / GR00T weights
export OUTPUT_ROOT=...        # outputs
export UPSTREAM_REPO=...      # GR00T-Dreams root
```

---

### Tutorial A · Cosmos Bridge action-conditioned (default smoke)

**Deck slides**: 35–36.  
**Proves**: action-conditioned video generation interface.  
**Does not prove**: dataset quality, GR1, or GR00T gains.

**A1. Dry-run (no GPU, no download)**

```bash
bash pipelines/cosmos_bridge/run_inference.sh \
  --dry-run \
  --input tests/fixtures/bridge_test_13
```

**A2. Real run (needs sample + weights)**

1. From the HF Dataset (after upload) or your own staging dir, prepare:
   - `rgb.mp4`
   - `13.json` (Bridge annotation)
2. Prepare checkpoints (official HF; see Resources):
   - `nvidia/Cosmos-Predict2-2B-Sample-Action-Conditioned` → `model-480p-4fps.pt`
   - `nvidia/Cosmos-Predict2-2B-Video2World` → `tokenizer/tokenizer.pth`
3. Apply the two patches in this repo (see above).
4. Plan or execute via the casebook launcher (`--execute` required to invoke GPU):

```bash
bash pipelines/cosmos_bridge/run_inference.sh \
  --input /path/to/bridge_test_13 \
  --checkpoint-root "$CHECKPOINT_ROOT" \
  --upstream-repo "$UPSTREAM_REPO" \
  --execute
```

5. Validate:

```bash
python3 scripts/write_bridge_metrics.py --check evidence/metrics/bridge_test_13.json
```

This casebook already records one measured metrics summary: `evidence/metrics/bridge_test_13.json` (24→13 frames, 640×480, 4 FPS out, etc.).

---

### Tutorial B · DreamGen → IDM → LeRobot → GR00T

**Deck slides**: 28–34.  
**Proves**: video generation count, IDM writeback, training load, 20k-step interface.  
**Does not prove**: rollout success rate.

**B1. Dry-run**

```bash
bash pipelines/dreamgen_gr00t/run_all.sh \
  --dry-run \
  --fixture tests/fixtures/dreamgen
```

**B2. Real-run stages (inside `UPSTREAM_REPO`, with paths resolved by this casebook’s launcher)**

| Stage | Artifact you need | Success predicate |
|---|---|---|
| generate | `OUTPUT_ROOT/videos/*.mp4` | Count = expected episodes (126 in the case); files non-empty and decodable |
| lerobot | `unified.data` | Parquet episode count matches |
| idm | `unified.data_idm` | Has `meta/modality.json`; episode count matches |
| finetune | `checkpoint-$MAX_STEPS` | e.g. 20000; **step evidence only** |

```bash
bash pipelines/dreamgen_gr00t/run_all.sh --help
# Real runs need DATA_ROOT / CHECKPOINT_ROOT / OUTPUT_ROOT / UPSTREAM_REPO
# Add --execute to invoke upstream; generate also needs GENERATE_CMD
# Non-empty output dirs are refused by default; add --allow-overwrite only when intentional
# Optional plot helpers: uv sync --extra plot   # see pyproject.toml
```

Plot loss (when you have `trainer_state.json`):

```bash
uv run scripts/plot_gr00t_loss.py /path/to/trainer_state.json evidence/plots/gr00t_loss.png
```

---

### Tutorial C · Upload large files to Hugging Face

See **[docs/HF_UPLOAD.md](docs/HF_UPLOAD.md)**. Prefer uploading:

1. Bridge `test/13` inputs/outputs (minimal)  
2. DreamGen 126 MP4  
3. `.data_idm`  
4. `trainer_state.json`

For remote large uploads: finish `hf auth login` on the server, set `SERVER_DATA_ROOT` and `HF_TOKEN`, then run `bash scripts/upload_remote_artifacts.sh`. The script is re-runnable; data goes to the Dataset, training trees and models to a private Model repo. Boundaries are in [upload audit](docs/upload-audit.md).

Local helper scripts:

```bash
python3 scripts/extract_video_keyframes.py /path/to/video.mp4 -o out/ --contact-sheet
python3 scripts/plot_bridge_action_curve.py tests/fixtures/bridge_test_13/13.json -o evidence/plots/bridge_action.png
uv run scripts/plot_gr00t_loss.py /path/to/trainer_state.json evidence/plots/gr00t_loss.png
```

---

## Repository layout

```text
docs/
  embodied-data-synthesis-methods.md  # main narrative + figures
  assets/                             # PPT media and page-render backups
  presentation-source.md              # final deck slide-by-slide source (44)
  research-survey.md                  # survey and evidence vocabulary
  method-comparison.md                # unified method comparison matrix
  idm-wam-interface.md                # IDM/WAM interface directions and acceptance
  experiment-handoff.md               # redacted experiment handoff
  vla-wam-deployment.md               # offline / online deployment notes
  HF_UPLOAD.md                        # large-file upload guide
third_party/wam/                      # FastWAM, LingBot-VA, Mimic-Video source-only snapshots
scripts/upload_remote_artifacts.sh    # resumable remote HF upload
pipelines/
  cosmos_bridge/                      # Tutorial A
  dreamgen_gr00t/                     # Tutorial B
scripts/                              # qa, scans, metrics, keyframes, action curves
patches/cosmos-predict2/              # two minimal Bridge inference patches
manifests/                            # provenance, artifacts, claim boundaries
evidence/
  flowcharts/                         # Mermaid + PNG for the report
  metrics/ schemas/ plots/
tests/fixtures/                       # dry-run fixtures
```

---

## Evidence boundaries

| Observation | Means | Does not mean |
|---|---|---|
| 126 MP4 | Batch generation finished | Task success |
| IDM `.data_idm` | Pseudo-actions written back | Sensor ground truth |
| GR00T 20k steps | Training interface reached N steps | Policy got stronger |
| Bridge `test/13` | Action-conditioned video interface | Overall dataset quality / cross-embodiment |
| WAM docs | Reference consumer | End-to-end training completed |

See `manifests/claim-status.md` and `manifests/artifacts.md`.
