# Experiment handoff: embodied data synthesis

This is the public experiment handoff for the repository. It records completed interface validation, artifact locations, and unfinished downstream experiments. It contains no passwords, private keys, machine-local paths, or model weights.

## Current conclusions

Two reviewable engineering routes are in place:

1. DreamGen action-free video → IDM pseudo-actions → LeRobot → GR00T finetune.
2. Cosmos action-conditioned: Bridge real actions → future video.

These routes prove the interfaces run. They do **not** prove synthetic data already improved policy success, robustness, or real-robot generalization.

## Evidence vocabulary

| Fact | May be stated as | Must not be stated as |
|---|---|---|
| 126 MP4 files | Batch video generation completed | 126 tasks all succeeded |
| 126 `.data_idm` episodes | IDM pseudo-actions written back | Real sensor actions |
| GR00T 20,000 steps | DataLoader, backprop, and checkpoint interface ran | Policy performance improved |
| Bridge `test/13` output | One-sample action-conditioned video interface ran | Overall dataset quality or embodiment transfer done |
| WAM reference docs | Useful for interface design and acceptance | This casebook completed end-to-end WAM training |

## Completed experiments

### DreamGen → IDM → GR00T

- Input: EVAL-175 GR1 first frames and language instructions.
- Output: 126 videos, 126 IDM episodes.
- Data: 44-D state, 44-D action, grouped by GR1 dual arms, hands, legs, neck, and waist.
- Training: GR00T N1-2B, `gr1_arms_waist`, 2 GPUs, batch size 8/GPU, 20,000 steps.
- Training record: `global_step=20000`, `train_loss≈0.0054622`, about 3.35 hours.
- Action nature: IDM pseudo-labels, not sensor ground truth.

### Cosmos action-conditioned Bridge

- Sample: Bridge `test/13`.
- Input: 24 frames, 640×480, 3 FPS video and real 7-D action annotation.
- Output: 13 frames, 640×480, 4 FPS video.
- Model: `Cosmos-Predict2-2B-Sample-Action-Conditioned`; tokenizer `Cosmos-Predict2-2B-Video2World`.
- Actions do not pass through IDM; provenance traces to Bridge annotations.
- Only a one-sample interface is validated so far — not action counterfactuals, multi-sample stats, or downstream control eval.

## Remote artifact locations

Data mounts inside containers usually map to the server data disk. Public docs use only these variables:

```text
$SERVER_HOME/                    code and light source files
$SERVER_DATA_ROOT/datasets/      datasets
$SERVER_DATA_ROOT/checkpoints/   model weights
$SERVER_DATA_ROOT/outputs/       outputs and logs
$SERVER_DATA_ROOT/cache/         HF / Torch caches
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

Selected shareable artifacts live on the Hugging Face Dataset:

<https://huggingface.co/datasets/wangyukai0908/embodied-data-synthesis-artifacts>

It is intended to hold the 126 videos, `.data_idm`, and Bridge smoke results. GR00T checkpoints, IDM checkpoints, Cosmos weights, and full training directories do not enter Git or that Dataset.

## Reproduction entry points

```bash
bash pipelines/cosmos_bridge/run_inference.sh --dry-run \
  --input tests/fixtures/bridge_test_13

bash pipelines/dreamgen_gr00t/run_all.sh --dry-run \
  --fixture tests/fixtures/dreamgen
```

Before a real run, pin upstream revisions, prepare data/weights/output dirs, and avoid overwriting non-empty directories. Full parameters are in the [README](../README.md) and each pipeline README.

## Known issues

- Older `imageio` / `av` combinations can break MP4 codecs or frame shapes; the recorded fix is `imageio=2.37.0`, `av=12.3.0`.
- Cosmos action-conditioned is strict about `action_dim`, conditioning frame count, output frame count, and temporal sampling.
- Before dual-GPU runs, check `CUDA_VISIBLE_DEVICES`, `torchrun --nproc_per_node`, and container GPU mapping so two ranks do not share one card.
- Large data, checkpoints, and caches belong on the server data volume, not the root partition or `$HOME`.

## Not yet done

- Per-video task success and physical-consistency labels for the DreamGen 126 set.
- Simulation / real-robot replay of IDM actions versus real actions.
- GR00T control baselines on real, synthetic, and mixed data.
- End-to-end DreamGen trajectory intake into FastWAM, LingBot-VA, or Mimic-Video.
- Multi-sample stats, counterfactual action tests, and downstream policy gains for Cosmos action-conditioned.

## Minimum experiment matrix after handoff

| Arm | Data | Purpose |
|---|---|---|
| A | Real / public Bridge or GR1 data | Establish a real-data baseline |
| B | DreamGen video + IDM pseudo-actions | Test the action-free world-model route |
| C | Real actions + Cosmos generated video | Test the action-conditioned vision route |
| D | A+B or A+C mix | Check whether synthesis helps or pollutes |

Keep cameras, action windows, training steps, replan rules, and trial counts fixed across arms. Report rollout success, failure modes, and generalization.
