# Config templates

This directory holds **example** environment templates only. Do not commit filled absolute paths.

| File | Use |
|---|---|
| `env.example.sh` | Shared `DATA_ROOT` / `CHECKPOINT_ROOT` / `OUTPUT_ROOT` / `UPSTREAM_REPO` exports |

Suggested local workflow:

```bash
cp configs/env.example.sh configs/env.local.sh   # gitignored via *.local.* if you prefer
# edit paths
source configs/env.local.sh
bash pipelines/cosmos_bridge/run_inference.sh --dry-run --input tests/fixtures/bridge_test_13
```

Real GPU runs still require an explicit `--execute` on the pipeline launchers.
