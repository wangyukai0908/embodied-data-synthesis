# Upload audit record

Inventory date: 2026-09-02. This note records categories, counts, and storage conventions only. It contains no machine-local absolute paths, passwords, or secrets.

## Conclusions

- The GitHub repository already holds code, docs, flowcharts, light metrics, and loss plots. QA, private-path scanning, and manifest checks all pass.
- The Hugging Face artifact Dataset could not be reconciled via API at audit time; there is no verifiable record of an actual upload in this pass. HF URLs in the README and manifests are target / historical conventions only. After network and token recovery, re-check.
- The server still holds full experiment artifacts. GR00T checkpoints, IDM / Cosmos / WAM weights, training directories, and caches were not uploaded and must not enter GitHub; obtain them via the upload script, official model URLs, or server handoff paths.
- EVAL-175 raw inputs, pre-IDM `.data`, full GR00T training directories, and WAM model trees remain unpublished. Whether to upload them depends on data licenses and the receiving party’s needs — do not upload by default.

## Server inventory

The server root convention is `$SERVER_DATA_ROOT` (usually mapped to the server data volume). The table below is the remote scan state at audit time.

| Location | Scan result | Public status | Handling advice |
|---|---:|---|---|
| `$SERVER_DATA_ROOT/dreamgen/datasets/EVAL-175` | 126 PNG + 126 instruction texts, ~174 MB | Not uploaded | Keep remote; decide only after data license review |
| `$SERVER_DATA_ROOT/dreamgen/outputs/eval175_gr1_videos` | 126 MP4 + 126 texts, ~208 MB | Pending HF reconcile / upload | Use HF as the share entry; remote is the working copy |
| `$SERVER_DATA_ROOT/dreamgen/run/eval175_gr1_unified.data` | 126 MP4 + 126 Parquet, ~13 MB | Pending upload | Pre-IDM control set; upload separately if needed |
| `$SERVER_DATA_ROOT/dreamgen/run/eval175_gr1_unified.data_idm` | 126 MP4 + 126 Parquet, ~16 MB | Pending HF reconcile / upload | Document that actions are IDM pseudo-labels |
| `$SERVER_DATA_ROOT/dreamgen/outputs/gr00t_finetune_eval175_gr1_20k` | ~150 GB with 20k training records and checkpoints | Not uploaded | Do not upload checkpoints; keep `trainer_state.json` / loss summaries |
| `$SERVER_DATA_ROOT/cosmos-action-bridge/inputs/bridge_test_13` | RGB video + annotation, ~348 KB | Selected materials registered | Keep the minimal sample under license terms |
| `$SERVER_DATA_ROOT/cosmos-action-bridge/inference/materials` | In/out video, keyframes, curves, logs, ~3.3 MB | Light evidence registered | Logs stay remote for audit only |
| `$SERVER_DATA_ROOT/dreamgen/checkpoints`, `$SERVER_DATA_ROOT/cosmos-action-bridge/checkpoints` | ~79 GB + 4.8 GB | Not uploaded | Point to official HF weights; do not copy into Git / HF artifacts |
| `$SERVER_DATA_ROOT/models/fastwam`, `$SERVER_DATA_ROOT/models/lingbot-va*`, `$SERVER_DATA_ROOT/models/mimic-video` | WAM models and caches | Not uploaded | Keep on server / external projects only |

## Local inventory

The workspace still has two mirror classes:

- `01_Research/Artifacts/DreamGen-EVAL175-20260817`: ~246 MB local evidence copy with videos, Parquet, instructions, and logs; duplicates server artifacts and is not the same as a public upload.
- `codes/<remote-data-mirror>`: ~222 MB light server mirror with 126 MP4, 252 Parquet, and PNG/JSON files; a local handoff copy, not part of the Git repo.
- `codes/<remote-project-mirror>`: ~2.1 GB source mirrors of GR00T-Dreams, Cosmos, FastWAM, LingBot-VA, Mimic-Video, etc.; obtain these projects via their pinned upstream revisions.

Repository `.gitignore` already blocks videos, Parquet, weights, caches, and local internal inventories. `manifests/internal/inventory.md` is for machine/server handoff only and is not published to GitHub.

## Still unpublished materials that may be valuable

1. EVAL-175 raw PNG / instructions: confirm redistribution rights first.
2. Pre-IDM `.data`: useful as a before/after writeback control, but not required for the minimal reproduction.
3. Full Bridge raw data or multi-sample inference results: currently only the `test/13` smoke sample.
4. WAM training / eval outputs: this repository has interface notes only — no FastWAM, LingBot-VA, or Mimic-Video end-to-end training evidence.

## Verification limits

The server scan for this audit used SSH. The Hugging Face API timed out and no token was available, so this pass cannot prove the target Dataset already contains these files. After network and credentials recover, reconcile the Dataset tree — especially file counts, sizes, and sha256.
