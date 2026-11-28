# DreamGen -> IDM -> LeRobot -> GR00T

Parameterized wrapper around owned orchestration. Upstream GR00T-Dreams stays external.

## Contract

| Variable | Meaning |
|---|---|
| `DATA_ROOT` | EVAL-175 style PNG+txt inputs |
| `CHECKPOINT_ROOT` | Cosmos / IDM / GR00T checkpoints |
| `OUTPUT_ROOT` | Videos, LeRobot, IDM, finetune outputs |
| `UPSTREAM_REPO` | Checkout of GR00T-Dreams at pinned revision |
| `MAX_STEPS` | Finetune steps (20k is step-count evidence only) |
| `GENERATE_CMD` | Required for `--execute` on the generate stage |

## Commands

```bash
# Default smoke (no GPU / no download)
bash pipelines/dreamgen_gr00t/run_all.sh --dry-run --fixture tests/fixtures/dreamgen

# Help
bash pipelines/dreamgen_gr00t/run_all.sh --help

# Plan only (prints upstream commands, exit 3)
bash pipelines/dreamgen_gr00t/run_all.sh \
  --data-root "$DATA_ROOT" \
  --checkpoint-root "$CHECKPOINT_ROOT" \
  --output-root "$OUTPUT_ROOT" \
  --upstream-repo "$UPSTREAM_REPO"

# Execute a single stage (example: finetune)
bash pipelines/dreamgen_gr00t/run_all.sh \
  --stage finetune \
  --data-root "$DATA_ROOT" \
  --checkpoint-root "$CHECKPOINT_ROOT" \
  --output-root "$OUTPUT_ROOT" \
  --upstream-repo "$UPSTREAM_REPO" \
  --execute
```

Real stages refuse to overwrite non-empty outputs unless `--allow-overwrite`.
`--execute` never downloads weights/datasets implicitly. Video generation still needs a host-owned `GENERATE_CMD` pointing at the pinned cosmos-predict2 DreamGen inference entrypoint.

## Claim boundary

| Observed | Means |
|---|---|
| 126 MP4 | Generation complete |
| 126 `.data_idm` episodes | IDM pseudo-actions written |
| `checkpoint-$MAX_STEPS` | Training interface reached N steps |
| Rollout success | **Not** established by this pipeline alone |
