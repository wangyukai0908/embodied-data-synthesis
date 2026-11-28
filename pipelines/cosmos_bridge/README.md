# Cosmos action-conditioned Bridge inference

Minimal one-sample route for Bridge `test/13`.

## Default smoke

```bash
bash pipelines/cosmos_bridge/run_inference.sh --dry-run --input tests/fixtures/bridge_test_13
```

## Real run prerequisites

- Upstream cosmos-predict2 at revision in `manifests/upstream-revisions.md`
- Casebook patches applied (`patches/cosmos-predict2/APPLY.md`)
- Staged `rgb.mp4` + annotation JSON (no implicit 30+ GiB archive download)
- Action-conditioned checkpoint + Video2World tokenizer under `CHECKPOINT_ROOT`
- Explicit `--execute` to invoke `examples/video2world_action.py`
- Explicit `--allow-download` only acknowledges HF fetch intent (download stays manual)

```bash
bash pipelines/cosmos_bridge/run_inference.sh \
  --input /path/to/bridge_test_13 \
  --output /path/to/out \
  --checkpoint-root "$CHECKPOINT_ROOT" \
  --upstream-repo "$UPSTREAM_REPO" \
  --num-gpus 2 \
  --execute
```

Without `--execute`, the launcher prints the exact plan and exits `3`.

## Metrics contract

Canonical metrics (after a real run) belong in `evidence/metrics/bridge_test_13.json` with:

- sample_id, input/output frames, resolution, fps, action_dim
- checkpoint/tokenizer revision, command, content hashes
- claim: action-conditioned video generation only
