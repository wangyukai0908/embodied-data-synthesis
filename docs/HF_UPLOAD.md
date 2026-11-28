# Hugging Face large-artifact upload guide

GitHub holds code and docs only. Put the artifacts below in a Hugging Face Dataset (or Model) repository.

Suggested Dataset name: `wangyukai0908/embodied-data-synthesis-artifacts` (change if needed).

## Suggested upload list

| Priority | Content | Approx. size | Manifest | Notes |
|---|---|---|---|---|
| P0 | Bridge `test/13` inputs + output video + keyframes | ~1–5 MB | A10, A11 | Minimal reproducible evidence |
| P0 | DreamGen 126×MP4 | ~207 MB | A2 | Generation-complete evidence ≠ task success |
| P0 | LeRobot `.data_idm` (126 episodes) | ~15 MB | A4 | IDM pseudo-action trajectories |
| P1 | LeRobot `.data` (pre-IDM) | ~12 MB | A3 | Control set |
| P1 | EVAL-175 input PNG + txt | ~172 MB | A1 | Upload only if the license allows |
| P2 | `trainer_state.json` + loss curve | small | A7 | 20k-step training evidence |
| Do not upload by default | IDM weights (~10 GB), GR00T ckpt (~19–150 GB), Cosmos weights (~4.5 GB) | large | A5–A9 | Point to official HF; self-trained weights only in a separate Model repo when needed |

## Recommended directory layout

```text
embodied-data-synthesis-artifacts/
  README.md                 # evidence boundaries + license
  bridge_test_13/
    rgb.mp4
    13.json
    bridge_test_13_official.mp4
    keyframes/
  dreamgen_eval175_gr1/
    videos/*.mp4            # 126
    lerobot_data_idm/       # full LeRobot tree
    lerobot_data/           # optional
  gr00t_finetune_20k/
    trainer_state.json
    loss.png                # optional
```

## Example upload commands

```bash
# First: pip install -U huggingface_hub && huggingface-cli login
huggingface-cli upload wangyukai0908/embodied-data-synthesis-artifacts \
  /path/to/bridge_test_13 \
  bridge_test_13 \
  --repo-type dataset

huggingface-cli upload wangyukai0908/embodied-data-synthesis-artifacts \
  /path/to/eval175_gr1_videos \
  dreamgen_eval175_gr1/videos \
  --repo-type dataset
```

After upload, put the Dataset URL back into the root `README.md` Resources section and update the Source column in `manifests/artifacts.md`.

## Remote batch upload for this project

EVAL-175 raw inputs, pre-IDM `.data`, and the full GR00T 20k training directory are covered by
`scripts/upload_remote_artifacts.sh`. The first two go to the Dataset; the ~150 GB training
directory goes to a separate private Model repo. The script uses `HfApi.upload_folder`, is
safe to re-run, and can resume after interruption.

```bash
export SERVER_DATA_ROOT=/path/to/server-data
export HF_TOKEN=hf_...
export HF_DATASET_REPO=wangyukai0908/embodied-data-synthesis-artifacts
export HF_MODEL_REPO=wangyukai0908/embodied-data-synthesis-checkpoints
bash scripts/upload_remote_artifacts.sh
```

The script can also upload IDM, Cosmos, FastWAM, LingBot-VA, and Mimic-Video weights, but that
path is refused by default. Set `HF_ALLOW_THIRD_PARTY_WEIGHTS=1` only after confirming each
upstream license and redistribution right. Logs, `outputs`, `runs`, and common cache dirs inside
model trees are excluded by default; set `HF_UPLOAD_CACHES=1` only if you truly need to archive
caches. Caches usually hold duplicate blobs, temps, and environment state — not reproducible
model releases — so keep that switch for private internal repos.

The uploader distinguishes directories from single files (for example some `.data` products) and
is safe to re-run; a later run reuses files already present on Hugging Face.
