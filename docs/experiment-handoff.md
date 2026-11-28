# Experiment handoff: embodied intelligence data synthesis

This is the public experiment handoff for the repository. It records completed interface validation, artifact locations, and unfinished downstream experiments. It does not include passwords, private keys, machine-local paths, or model weights.

## Current conclusions

Two reviewable engineering paths are in place:

1. DreamGen action-free video → IDM pseudo-actions → LeRobot → GR00T fine-tuning.
2. Cosmos action-conditioned: Bridge real actions → future video.

These paths show that the interfaces run. They do **not** show that synthetic data has improved policy success rate, robustness, or real-robot generalization.

## Evidence framing

| Fact | May be stated as | Must not be stated as |
|---|---|---|
| 126 MP4s | Batch video generation complete | All 126 tasks succeeded |
| 126 `.data_idm` episodes | IDM pseudo-actions written back | Real sensor actions |
| GR00T 20,000 steps | DataLoader, backprop, and checkpoint interface exercised | Policy performance gain |
| Bridge `test/13` output | One-sample action-conditioned video interface exercised | Overall data quality or embodiment transfer complete |
| WAM reference docs | Useful for interface design and acceptance | End-to-end WAM training completed in this repo |

## Completed experiments

### DreamGen → IDM → GR00T

- Input: EVAL-175 GR1 first frames and language instructions.
- Output: 126 videos, 126 IDM episodes.
- Data: 44-D state, 44-D action, grouped by GR1 dual arms, dual hands, dual legs, neck, and waist.
- Training: GR00T N1-2B, `gr1_arms_waist`, 2 GPUs, batch size 8/GPU, 20,000 steps.
- Training record: `global_step=20000`, `train_loss≈0.0054622`, about 3.35 hours.
- Action nature: IDM pseudo-labels, not sensor ground truth.

### Cosmos action-conditioned Bridge

- Sample: Bridge `test/13`.
- Input: 24-frame, 640×480, 3 FPS video and real 7D action annotation.
- Output: 13-frame, 640×480, 4 FPS video.
- Model: `Cosmos-Predict2-2B-Sample-Action-Conditioned`; tokenizer `Cosmos-Predict2-2B-Video2World`.
- Actions do not go through IDM; provenance traces to Bridge annotation.
- Only a one-sample interface has been validated so far—no action counterfactuals, multi-sample stats, or downstream control evaluation yet.

## Remote artifact locations

Data mount points inside the container usually map to the server data disk. Public docs use only these variables:

```text
$SERVER_HOME/                    code and lightweight source files
$SERVER_DATA_ROOT/datasets/      datasets
$SERVER_DATA_ROOT/checkpoints/   model weights
$SERVER_DATA_ROOT/outputs/       outputs and logs
$SERVER_DATA_ROOT/cache/         HF/Torch caches
```

Primary project artifacts:

```text
$SERVER_DATA_ROOT/dreamgen/datasets/EVAL-175/
$SERVER_DATA_ROOT/dreamgen/outputs/eval175_gr1_videos/
$SERVER_DATA_ROOT/dreamgen/run/eval175_gr1_unified.data
$SERVER_DATA_ROOT/dreamgen/run/eval175_gr1_unified.data_idm
$SERVER_DATA_ROOT/dreamgen/outputs/gr00t_finetune_eval175_gr1_20k/
$SERVER_DATA_ROOT/cosmos-action-bridge/inference/bridge_test_13_official.mp4
```

Selected shareable artifacts are on the Hugging Face Dataset:

<https://huggingface.co/datasets/wangyukai0908/embodied-data-synthesis-artifacts>

That includes 126 videos, `.data_idm`, and Bridge smoke results. GR00T checkpoints, IDM checkpoints, Cosmos weights, and full training directories are not in Git or that Dataset.

## Reproduction entry points

```bash
bash pipelines/cosmos_bridge/run_inference.sh --dry-run \
  --input tests/fixtures/bridge_test_13

bash pipelines/dreamgen_gr00t/run_all.sh --dry-run \
  --fixture tests/fixtures/dreamgen
```

Before a real run, pin upstream revisions, prepare data / weights / output dirs, and avoid overwriting non-empty directories. Full parameters are in the [README](../README.md) and each pipeline README.

## Known issues

- Older `imageio` / `av` combinations can cause MP4 codec or frame-shape errors; the recorded fix is `imageio=2.37.0`, `av=12.3.0`.
- Cosmos action-conditioned has strict constraints on action_dim, conditioning frame count, output frame count, and temporal sampling.
- Before dual-GPU runs, check `CUDA_VISIBLE_DEVICES`, `torchrun --nproc_per_node`, and container GPU mapping so two ranks do not share one card.
- Large data, checkpoints, and caches belong under `/mnt/data`, not the root partition or `/home`.

## Not yet done

- Per-video task success and physical-consistency labels for the DreamGen 126 videos.
- Sim / real-robot replay of IDM actions against real actions.
- GR00T control baselines on real, synthetic, and mixed data.
- End-to-end validation of DreamGen trajectories into FastWAM, LingBot-VA, or Mimic-Video.
- Multi-sample stats, counterfactual action tests, and downstream policy gains for Cosmos action-conditioned.

## Minimum experiment matrix after handoff

| Group | Data | Purpose |
|---|---|---|
| A | Real / public Bridge or GR1 data | Establish a real-data baseline |
| B | DreamGen video + IDM pseudo-actions | Test the action-free world-model route |
| C | Real actions + Cosmos-generated video | Test the action-conditioned vision route |
| D | A+B or A+C mix | Check whether synthetic data helps or contaminates |

Keep cameras, action windows, training steps, replan rules, and trial counts fixed across groups. Report rollout success rate, failure modes, and generalization.
