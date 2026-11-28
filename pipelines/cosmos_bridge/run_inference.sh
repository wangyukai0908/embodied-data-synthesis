#!/usr/bin/env bash
# Cosmos action-conditioned Bridge inference (minimal one-sample launcher).
# Default: --dry-run. Real GPU invocation requires explicit --execute.
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../.." && pwd)

INPUT_DIR=""
OUTPUT_DIR=""
CHECKPOINT_ROOT=""
UPSTREAM_REPO=""
CONTAINER=""
DRY_RUN=0
ALLOW_DOWNLOAD=0
EXECUTE=0
NUM_GPUS=${NUM_GPUS:-2}
SAMPLE_ID=${SAMPLE_ID:-bridge_test_13}
PYTHON_BIN=${PYTHON_BIN:-python3}

usage() {
  cat <<'EOF'
Usage: run_inference.sh [options]

  --input DIR               Directory with rgb.mp4 + annotation JSON
  --output DIR              Output directory for video + metrics.json
  --checkpoint-root PATH    Cosmos checkpoints root
  --upstream-repo PATH      cosmos-predict2 checkout (pinned revision)
  --container NAME          Optional docker container (host --execute only when empty)
  --sample-id ID            Sample id for metrics (default bridge_test_13)
  --num-gpus N              Upstream --num_gpus / torchrun nproc (default 2)
  --dry-run                 Resolve paths only; no network/GPU
  --execute                 Actually invoke upstream examples/video2world_action.py
  --allow-download          Acknowledge HF download intent (still manual)
  -h|--help

Default smoke:
  bash pipelines/cosmos_bridge/run_inference.sh --dry-run --input tests/fixtures/bridge_test_13

Without --execute, a real-path plan is printed and the script exits 3.
This route is action-conditioned video generation using real Bridge annotations.
It is not IDM pseudo-action recovery and not a GR00T policy gain claim.
EOF
}

if [[ $# -eq 0 ]]; then
  DRY_RUN=1
  INPUT_DIR="$REPO_ROOT/tests/fixtures/bridge_test_13"
fi

while [[ $# -gt 0 ]]; do
  case "$1" in
    --input) INPUT_DIR=$2; shift 2 ;;
    --output) OUTPUT_DIR=$2; shift 2 ;;
    --checkpoint-root) CHECKPOINT_ROOT=$2; shift 2 ;;
    --upstream-repo) UPSTREAM_REPO=$2; shift 2 ;;
    --container) CONTAINER=$2; shift 2 ;;
    --sample-id) SAMPLE_ID=$2; shift 2 ;;
    --num-gpus) NUM_GPUS=$2; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --execute) EXECUTE=1; shift ;;
    --allow-download) ALLOW_DOWNLOAD=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 2 ;;
  esac
done

INPUT_DIR=${INPUT_DIR:-$REPO_ROOT/tests/fixtures/bridge_test_13}
OUTPUT_DIR=${OUTPUT_DIR:-$INPUT_DIR/outputs}

VIDEO="$INPUT_DIR/rgb.mp4"
ANNOTATION=$(find "$INPUT_DIR" -maxdepth 1 -type f -name '*.json' ! -name 'metrics.json' ! -name 'fixture_manifest.json' ! -name '*.dry-run.json' | head -n 1 || true)

echo "repo_root=$REPO_ROOT dry_run=$DRY_RUN execute=$EXECUTE sample_id=$SAMPLE_ID"
echo "input=$INPUT_DIR output=$OUTPUT_DIR"
echo "video=$VIDEO annotation=${ANNOTATION:-<missing>}"

if [[ ! -d "$INPUT_DIR" ]]; then
  echo "Missing input dir: $INPUT_DIR" >&2
  exit 2
fi

if (( DRY_RUN )); then
  if [[ ! -f "$INPUT_DIR/fixture_manifest.json" && ! -f "$VIDEO" ]]; then
    echo "Fixture incomplete: need fixture_manifest.json or rgb.mp4" >&2
    exit 2
  fi
  mkdir -p "$OUTPUT_DIR"
  cat > "$OUTPUT_DIR/metrics.dry-run.json" <<EOF
{
  "sample_id": "$SAMPLE_ID",
  "mode": "dry-run",
  "input_dir": "$INPUT_DIR",
  "claim": "action-conditioned video generation interface only",
  "not_claims": ["IDM pseudo-action recovery", "GR00T policy gain", "dataset quality"]
}
EOF
  echo "dry-run OK -> $OUTPUT_DIR/metrics.dry-run.json"
  exit 0
fi

if [[ ! -f "$VIDEO" || -z "$ANNOTATION" || ! -f "$ANNOTATION" ]]; then
  echo "Missing inference input. This launcher does not download the Bridge archive." >&2
  echo "Required: $VIDEO and a *.json annotation beside it." >&2
  exit 2
fi

if [[ -z "$UPSTREAM_REPO" || -z "$CHECKPOINT_ROOT" ]]; then
  echo "Real run requires --upstream-repo and --checkpoint-root" >&2
  exit 2
fi

CKPT="$CHECKPOINT_ROOT/nvidia/Cosmos-Predict2-2B-Sample-Action-Conditioned/model-480p-4fps.pt"
TOK="$CHECKPOINT_ROOT/nvidia/Cosmos-Predict2-2B-Video2World/tokenizer/tokenizer.pth"
EXAMPLE="$UPSTREAM_REPO/examples/video2world_action.py"

if [[ ! -s "$CKPT" || ! -s "$TOK" ]]; then
  if (( ALLOW_DOWNLOAD )); then
    echo "Checkpoints missing; --allow-download set but download must be performed with your HF tooling against CHECKPOINT_ROOT." >&2
    echo "Refusing to embed host/container-specific download commands." >&2
    exit 3
  fi
  echo "Missing checkpoints. Re-run with staged files or --allow-download after configuring HF access." >&2
  exit 2
fi

if [[ ! -f "$EXAMPLE" ]]; then
  echo "Missing upstream example: $EXAMPLE" >&2
  exit 2
fi

mkdir -p "$OUTPUT_DIR"
OUT_VIDEO="$OUTPUT_DIR/${SAMPLE_ID}_official.mp4"

ARGS=(
  --model_size 2B
  --num_conditional_frames 1
  --guidance 0
  --seed 0
  --disable_guardrail
  --disable_prompt_refiner
  --input_video "$VIDEO"
  --input_annotation "$ANNOTATION"
  --save_path "$OUT_VIDEO"
  --dit_path "$CKPT"
  --num_gpus "$NUM_GPUS"
)

echo "Plan: invoke $EXAMPLE from $UPSTREAM_REPO"
printf '  %q' "${ARGS[@]}"; echo
echo "Tokenizer present (pipeline config): $TOK"
echo "Container override: ${CONTAINER:-<host>}"

if (( ! EXECUTE )); then
  echo "Plan only. Re-run with --execute to invoke upstream (host python/torchrun)." >&2
  echo "After success, write evidence/metrics via scripts/write_bridge_metrics.py" >&2
  exit 3
fi

if [[ -n "$CONTAINER" ]]; then
  echo "--execute with --container is not auto-wired (avoids private docker names). Run on the host or exec manually." >&2
  exit 3
fi

cd "$UPSTREAM_REPO"
if (( NUM_GPUS > 1 )); then
  echo "Executing: torchrun --nproc_per_node=$NUM_GPUS examples/video2world_action.py ..."
  torchrun --nproc_per_node="$NUM_GPUS" examples/video2world_action.py "${ARGS[@]}"
else
  echo "Executing: $PYTHON_BIN examples/video2world_action.py ..."
  "$PYTHON_BIN" examples/video2world_action.py "${ARGS[@]}"
fi

echo "DONE sample_id=$SAMPLE_ID output=$OUT_VIDEO"
echo "Next: python3 $REPO_ROOT/scripts/write_bridge_metrics.py --check $REPO_ROOT/evidence/metrics/bridge_test_13.json"
