# Upload audit record

Inventory date: 2026-09-02. This note records categories, counts, and storage conventions only—no machine-local absolute paths, passwords, or keys.

## Conclusions

- The GitHub repository already holds code, docs, flowcharts, lightweight metrics, and loss plots; QA, private-path scanning, and manifest checks all passed.
- The Hugging Face artifact Dataset could not be reconciled via API at audit time; there is no verifiable record of an actual upload in this pass. HF URLs in the README and manifests are target-repo / historical conventions only—re-check after network and token are restored.
- The server still holds full experiment artifacts. GR00T checkpoints, IDM/Cosmos/WAM weights, training directories, and caches were not uploaded and must not go into GitHub; obtain them via upload scripts, official model URLs, or server handoff paths.
- EVAL-175 raw inputs, pre-IDM `.data`, the full GR00T training directory, and WAM model directories remain unpublished. Whether to upload depends on data licenses and the receiving party’s needs—do not upload by default.

## Server inventory

The server root convention is `$SERVER_DATA_ROOT` (usually mapped to the server data disk). The table below is the current state from remote scanning.

| Location | Scan result | Public status | Recommended action |
|---|---:|---|---|
| `$SERVER_DATA_ROOT/dreamgen/datasets/EVAL-175` | 126 PNG + 126 instruction texts, ~174 MB | Not uploaded | Keep remote; decide after data license confirmation |
| `$SERVER_DATA_ROOT/dreamgen/outputs/eval175_gr1_videos` | 126 MP4 + 126 texts, ~208 MB | Pending HF reconcile / upload | Use HF as the share entry; keep remote as working copy |
| `$SERVER_DATA_ROOT/dreamgen/run/eval175_gr1_unified.data` | 126 MP4 + 126 Parquet, ~13 MB | Pending upload | Pre-IDM control; upload separately if needed |
| `$SERVER_DATA_ROOT/dreamgen/run/eval175_gr1_unified.data_idm` | 126 MP4 + 126 Parquet, ~16 MB | Pending HF reconcile / upload | Note that actions are IDM pseudo-labels |
| `$SERVER_DATA_ROOT/dreamgen/outputs/gr00t_finetune_eval175_gr1_20k` | ~150 GB, including 20k training records and checkpoints | Not uploaded | Do not upload checkpoints; keep `trainer_state.json` / loss summaries only |
| `$SERVER_DATA_ROOT/cosmos-action-bridge/inputs/bridge_test_13` | RGB video + annotation, ~348 KB | Selected materials registered | Keep the minimal sample per license |
| `$SERVER_DATA_ROOT/cosmos-action-bridge/inference/materials` | Input/output video, keyframes, curves, logs, ~3.3 MB | Lightweight evidence registered | Logs are remote review material only |
| `$SERVER_DATA_ROOT/dreamgen/checkpoints`, `$SERVER_DATA_ROOT/cosmos-action-bridge/checkpoints` | ~79 GB + 4.8 GB | Not uploaded | Use official HF weight URLs; do not copy into Git / HF artifacts |
| `$SERVER_DATA_ROOT/models/fastwam`, `$SERVER_DATA_ROOT/models/lingbot-va*`, `$SERVER_DATA_ROOT/models/mimic-video` | WAM models and caches | Not uploaded | Keep on server / external projects only; not part of this repo’s artifacts |

## Local inventory

The workspace still has two kinds of mirrors:

- `01_Research/Artifacts/DreamGen-EVAL175-20260817`: ~246 MB local evidence copy with videos, Parquet, instructions, and logs; overlaps server artifacts and does **not** mean a public upload already happened.
- `codes/<remote-data-mirror>`: ~222 MB mirror of lightweight server dirs, including 126 MP4s, 252 Parquet files, and PNG/JSON etc.; a local handoff copy, not part of the Git repo.
- `codes/<remote-project-mirror>`: ~2.1 GB source mirrors for GR00T-Dreams, Cosmos, FastWAM, LingBot-VA, Mimic-Video, etc.; obtain these projects via their upstream revisions.

The repo `.gitignore` already blocks videos, Parquet, weights, caches, and local internal inventories. `manifests/internal/inventory.md` is for machine/server handoff only and is not published to GitHub.

## Still not uploaded but potentially useful

1. EVAL-175 raw PNG/instructions: confirm dataset redistribution license first.
2. Pre-IDM `.data`: useful as a before/after action-writeback control, but not required for the current minimal reproduction.
3. Full Bridge raw data or multi-sample inference results: only the `test/13` smoke sample exists today.
4. WAM training/eval outputs: this repo has interface notes only—no end-to-end FastWAM, LingBot-VA, or Mimic-Video training evidence.

## Verification limits

Server scanning for this audit used SSH. The Hugging Face API timed out and no token was available, so it is not proven that the target repo already contains these files. After network and credentials are restored, run a Dataset tree reconcile focused on file counts, sizes, and sha256.
