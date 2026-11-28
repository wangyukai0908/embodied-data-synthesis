# Embodied Data Synthesis Methods

The core of embodied data synthesis is not simply increasing the number of videos. It is filling gaps in tasks, scenes, and embodiment distributions that real robot data struggles to cover, then packaging those variations back into trajectories that are verifiable, trainable, and usable in deployment feedback loops.

This document is derived from the final company presentation deck (final company deck; historical Chinese filename preserved only in `manifests/source-of-truth.md`). The body keeps editable narrative, tables, and original images extracted from the PPTX. Page renders are layout backups only and live under `assets/slide_*.png`; they are not embedded in the prose.

## Part 1: Problem definition and industry-chain position

Real robot data is constrained at once by collection cost, device count, operator experience, and safety. A task may be recorded repeatedly in a few rooms, on a few objects, and on a single embodiment, yet still miss long-tail objects, occlusions, lighting changes, rare failures, and cross-robot morphologies. Synthesis therefore does not replace real data; it expands the control structure already present in real data onto a broader distribution.

### What we synthesize is trainable trajectories

A video only shows that “the pixels changed.” It does not automatically say what action the robot executed. A trainable embodied trajectory must satisfy five contracts at once: vision, state, language, action, and time. Vision describes the environment and interaction; state describes the embodiment itself; language describes task intent; action defines the control quantities the policy must output; time binds every modality to the same episode and control frequency.

![GR00T data sources](assets/pkg_image8.png)
![GR00T data mixing](assets/pkg_image9.png)

Real data remains the anchor of the physical and control distribution, but collection, labeling, and reproduction are expensive. Synthetic data is good for targeted scale, variation, and long-tail coverage, yet it must pass action consistency, field completeness, and downstream training quality gates. Only trajectories that pass acceptance deserve to enter a VLA training set.

### Data synthesis sits in the middle of the industry chain

The industry chain is a closed loop: robots and sensors produce raw observations; teleoperation or planners produce demonstrations; data engineering cleans, formats, and computes statistics; data synthesis expands coverage; then VLA or world-model training begins, followed by simulation and real-robot validation. Failure samples feed back into new collection and synthesis. Synthesis sits between data engineering and model training, but evaluation criteria come from final deployment, not from the generator alone.

GR00T treats real-world data, synthetic data, human video, and Neural Trajectories as distinct sources. They are not naturally compatible in action supervision, embodiment, coordinate frames, or schema. A synthesis pipeline must therefore bring expanded coverage back under a unified data contract instead of simply stacking samples.

## Part 2: A trainable embodied trajectory

Embodied data is not “an MP4.” It is a time-aligned multimodal record. Vision may include RGB, depth, segmentation, point clouds, and multiple views. State may include joint positions, velocities, torques, end-effector poses, gripper, base, and human proprioception. Language includes task instructions, step descriptions, and goal states. Actions may be joint, end-effector, gripper, whole-body, or mobile-base control. Time fields include frame index, timestamp, episode, sampling rate, and action chunks.

Action meaning differs across robots. A single arm is often end-effector 6D pose plus gripper, or per-joint position/velocity/torque. Dual arms need left/right representations kept in sync. Mobile manipulation adds base linear and angular velocity. Humanoids must describe arms, torso, head, legs, and fingers at high dimensionality. Coordinate frames, control frequency, normalization statistics, and embodiment tags must be stored together; otherwise the same numeric value can mean entirely different controls on different embodiments.

### How file formats carry trajectories

In the LeRobot layout, MP4 stores observation frames, Parquet stores state, action, and time indices, and metadata defines tasks, embodiment, field maps, camera info, and normalization statistics. Together they form an episode a DataLoader can read. Missing any part can leave training with images only, or make predicted actions impossible to map back to a real control interface.

![LeRobot file layout](assets/pkg_image10.png)

## Part 3: Method taxonomy for embodied data synthesis

Compare methods along three axes at once: whether the environment is real or simulated; whether the generated object is imagery, trajectories, or action labels; and whether action supervision comes from real control, planners, retargeting estimates, or model pseudo-labels. That avoids mistaking “photorealistic video” for “directly trainable policy data.”

![Method taxonomy](assets/pkg_image11.png)
![Trainability ladder](assets/pkg_image12.png)

### Simulation and programmatic generation

Isaac Lab, MuJoCo, SAPIEN, RoboCasa, LIBERO, and RoboSuite can start from environment, task, and robot configs, then roll out scripts, planners, or expert policies to produce vision, state, and action together. Domain randomization scales scenes quickly, and action supervision is naturally consistent with simulator state. Main risks are the sim2real gap, contact modeling, and visual realism. Acceptance should look at task success, collision rate, action executability, and real-robot transfer.

![Simulation and expert rollout](assets/pkg_image13.png)

### Real-trajectory recombination and demonstration augmentation

MimicGen splits a real or simulated demonstration into reusable subtasks, then transforms, concatenates, and replays them in new scenes using object-relative poses. The output remains a full trajectory with state and action; supervision comes from retargeting the original demonstration, so it can usually enter a VLA directly. Replay failures, collisions, penetrations, or temporal breaks must be filtered; coverage is limited by the original demonstrations and retargeting quality.

![MimicGen demonstration retargeting](assets/pkg_image14.png)

### Human and internet video to embodied data

These methods estimate pose, track objects, and infer 3D/contact from human or internet video, then produce robot candidate trajectories via retargeting, optimization, and language step completion. They can yield far broader task and scene coverage than robot logs, but occlusion creates pose ambiguity and human action spaces are not equivalent to robot control spaces. Candidates must be replayed in simulation or on hardware to check collision, reachability, contact, and task outcome.

### Action-free video world models

Models such as DreamGen answer “what might happen next” from text and a first frame. Inputs are usually task text, a first frame, and an initial scene; outputs are visual futures without joint actions. They are useful for visual variation and long-tail environments, but lack action supervision. For VLA use, an IDM or other inverse-dynamics model must recover pseudo-labels from video. Generated video alone is not a complete robot trajectory.

### Action-conditioned video world models

Action-conditioned models answer “what will we see after executing this action sequence.” Inputs are a first frame and real or planned actions; an Action Conditioner injects actions into Cosmos Predict2 and emits future video. Action supervision comes from an external control sequence, not from guessing actions out of pixels. Evaluation focuses on action following, object motion, contact, and long-horizon consistency. Control intent is preserved, but the video must still be checked for faithful reflection of the actions.

![Action-conditioned model](assets/pkg_image15.png)

## Part 4: Engineering validation from generated video to VLA

### DreamGen: IDM turns visual change back into action

The DreamGen route generates video from a first frame and task instruction. IDM then consumes multi-timestep visual conditions and embodiment information to predict a 16-step action chunk. Post-processing includes denormalization, field recovery, and sliding-window averaging before writing actions back into a LeRobot episode. These actions are model pseudo-labels, not real control logs, so embodiment fit, action ranges, smoothness, and action–vision consistency need separate checks.

![IDM mechanism](assets/pkg_image16.png)
![Action chunk prediction](assets/pkg_image17.png)
![DreamGen components](assets/pkg_image18.png)

The engineering loop is: first frame + instruction → Cosmos/DreamGen video → IDM pseudo-actions → LeRobot trajectories → GR00T load and finetune. All five contracts must reach the training loader; adding videos alone does not prove data value.

### GR00T: how a VLA consumes trajectories

GR00T N1 encodes vision and language as task semantics, uses state and embodiment tags as constraints on action semantics, and emits executable action chunks from an action head. Training samples need strict correspondence among observation, language, state, action, and time. At inference the model rolls action chunks from current observations and keeps receiving new observations.

![GR00T model structure](assets/pkg_image19.png)
![GR00T action head](assets/pkg_image20.png)

GR00T’s data layer can mix real robot trajectories, simulation trajectories, human video, and Neural Trajectories, but supervision strength differs by source. Real trajectories calibrate the control distribution; simulation provides structured scale; generated video expands visual coverage. Final evaluation still needs rollout success, robustness, and generalization — not loss or image quality alone.

### DreamGen engineering evidence

The current pipeline already connects “video generation → action recovery → trajectory packaging → VLA finetune”: `.data_idm` enters DataConfig and DataLoader, then GR00T-N1-2B reads it. The verified boundary is format conversion, training load, and gradient updates. It does not yet prove synthetic trajectories beat real or simulated data, and a single-task result must not be extrapolated to overall quality.

![DreamGen code and data structures](assets/pkg_image21.png)
![DreamGen run results](assets/pkg_image22.png)
![DreamGen trajectory outputs](assets/pkg_image23.png)
![Generated-video keyframes](assets/pkg_image24.png)
![Generated-sample comparison](assets/pkg_image25.png)

In the recorded run, the text-conditioned route produced 126 videos and matching IDM episodes; GR00T training reached 20k steps, showing the data loads, gradients update, and training continues. Follow-up work must add matched-baseline rollouts, task success, robustness, and cross-scene generalization. Loss decrease is not control gain.

### Cosmos action-conditioned Bridge

The second route uses Bridge `test/13` first frames and real action sequences with `Cosmos-Predict2-2B-Sample-Action-Conditioned` to generate future video. The base tokenizer is `Cosmos-Predict2-2B-Video2World`. Actions come from real annotations and do not pass through IDM. Dual A100s already ran the official inference path.

![Bridge input and action conditioning](assets/pkg_image26.png)
![Bridge action curves](assets/pkg_image27.png)
![Bridge keyframes](assets/pkg_image28.png)
![Bridge video comparison](assets/pkg_image29.png)

This sample uses 24 frames at 640×480 and 3 FPS in, and 13 frames at 640×480 and 4 FPS out. The case proves that the “video generation under real action conditions” interface runs. It does not prove overall dataset quality, nor GR00T, WAM, or real-robot success gains. Presentations should show first frame, action curves, generated keyframes, and original/generated video side by side.

### WAM: how action prediction differs from IDM

IDM goes “future vision → action”: it restores pseudo-supervision for videos without action labels. WAM goes “current vision or world representation → action”: it decodes video representations into control outputs. FastWAM emphasizes video representations in training and direct actions at inference. LingBot-VA jointly uses vision, language, and state, with interface risk concentrated in state fields and embodiment tags. Mimic-Video decodes Cosmos features into actions. All three require checking frame counts, feature layers, action windows, statistics, and embodiment schema before deciding whether DreamGen trajectories can plug in.

![FastWAM, LingBot-VA, Mimic-Video comparison](assets/pkg_image30.png)
![WAM action interface](assets/pkg_image31.png)
![WAM feature-to-action decoding](assets/pkg_image32.png)

WAM can be a potential consumer of synthetic data, but “can read the data” and “benefits from synthetic data” are different claims. The minimum validation order is: load schema → align I/O dimensions → check action error → simulation or real-robot rollout → compare against a real-data baseline.

For a fuller cross-method comparison see [`method-comparison.md`](method-comparison.md). For IDM vs WAM inputs, outputs, and evidence boundaries see [`idm-wam-interface.md`](idm-wam-interface.md).

## Method choice and quality gates

| Method | Action supervision source | Directly trainable for VLA | Main value | Main risk |
| --- | --- | --- | --- | --- |
| Simulation / expert rollout | Simulator or controller | Yes | Scale and structured actions | sim2real gap |
| MimicGen | Demonstration retargeting | Yes | Task composition | Replay failure; limited composition space |
| Human video | Pose estimation and retargeting | Conditional | Scene coverage | Control spaces not equivalent |
| Action-free world model | None; needs IDM | No | Visual futures | Pseudo-action quality |
| Action-conditioned world model | Real or planned actions | Conditional | Action–vision alignment | Physical consistency |
| IDM | Model pseudo-labels | Conditional | Restores action supervision | Error accumulation |
| WAM | Trajectory supervision | Yes | Direct action prediction | Interface and embodiment dependence |

Synthetic data should pass at least six gates: files and decoding, visual consistency, temporal alignment, legal action/state values, training load, and policy success. Readable files, complete frames, coherent object motion, aligned frame/timestamp/episode fields, in-range actions without NaNs, and a loadable DataLoader only show that data is usable. True effectiveness still depends on rollout success, robustness, and generalization.

## Mainstream route and summary

The mainstream is not a single model. It is “real trajectories as anchor + simulation for structure and scale + world models for vision and long-tail + automatic quality gates + downstream closed loop.” Future focus will shift toward action-conditioned world models, digital twins, cross-embodiment schemas, failure-driven generation, and VLA-driven requests for new collection and synthesis. Evaluation will move from visual similarity to downstream control success.

Core conclusions: what we synthesize is verifiable embodied trajectories, not merely video; a complete trajectory must satisfy the vision, state, language, action, and time contracts; method differences start from generated object and action-supervision source, not visual realism; the most reliable engineering route mixes real anchors, simulation structure, and world-model vision; final acceptance should look at rollout success, robustness, and generalization — not loss or video aesthetics alone.

## Original media index

The following original images were extracted from the final PPTX `ppt/media/` tree into `assets/`. The body already cites them by meaning; assets not used directly in the narrative are retained for later editing or re-layout.

![Embedded PPT media](assets/pkg_image1.jpeg)
![Embedded PPT media](assets/pkg_image2.png)
![Embedded PPT media](assets/pkg_image3.png)
![Embedded PPT media](assets/pkg_image4.png)
![Embedded PPT media](assets/pkg_image5.png)
![Embedded PPT media](assets/pkg_image6.png)
![Embedded PPT media](assets/pkg_image7.png)
