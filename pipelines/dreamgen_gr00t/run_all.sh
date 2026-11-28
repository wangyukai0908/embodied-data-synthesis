#!/usr/bin/env bash
# DreamGen -> IDM -> LeRobot -> GR00T staged launcher (parameterized).
# Default: --dry-run (no network, no GPU, no large downloads).
# Real GPU/upstream invocation requires explicit --execute.
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../.." && pwd)

DATA_ROOT=${DATA_ROOT:-}
CHECKPOINT_ROOT=${CHECKPOINT_ROOT:-}
OUTPUT_ROOT=${OUTPUT_ROOT:-}
UPSTREAM_REPO=${UPSTREAM_REPO:-}
MAX_STEPS=${MAX_STEPS:-20000}
BATCH_SIZE=${BATCH_SIZE:-8}
SAVE_STEPS=${SAVE_STEPS:-1000}
NUM_GPUS=${NUM_GPUS:-2}
EXPECTED_EPISODES=${EXPECTED_EPISODES:-126}
IDM_CHECKPOINT=${IDM_CHECKPOINT:-}
GR00T_BASE_MODEL=${GR00T_BASE_MODEL:-nvidia/GR00T-N1-2B}
DATA_CONFIG=${DATA_CONFIG:-gr1_arms_waist}
EMBODIMENT_TAG=${EMBODIMENT_TAG:-gr1}
GENERATE_CMD=${GENERATE_CMD:-}
PYTHON_BIN=${PYTHON_BIN:-python3}
DRY_RUN=0
EXECUTE=0
FIXTURE=""
STAGE=all
ALLOW_OVERWRITE=0

usage() {
  cat <<'EOF'
Usage: run_all.sh [options]

Environment / options:
  --data-root PATH          EVAL-175 style inputs (or DATA_ROOT)
  --checkpoint-root PATH    Model checkpoints (or CHECKPOINT_ROOT)
  --output-root PATH        Run outputs (or OUTPUT_ROOT)
  --upstream-repo PATH      GR00T-Dreams checkout (or UPSTREAM_REPO)
  --max-steps N             GR00T finetune steps (default 20000)
  --batch-size N            Per-GPU batch size
  --num-gpus N              GPUs for IDM/finetune
  --expected-episodes N     Validation count (default 126)
  --stage NAME              all|prepare|generate|lerobot|idm|finetune
  --fixture DIR             Use tests/fixtures/dreamgen style layout
  --dry-run                 Resolve paths and print plan only
  --execute                 Invoke upstream entrypoints (still no implicit downloads)
  --allow-overwrite         Permit non-empty output dirs (dangerous)
  -h|--help                 Show help

Optional env for --execute:
  GENERATE_CMD              Shell command that writes MP4s under OUTPUT_ROOT/videos
  IDM_CHECKPOINT            Local IDM dir or HF id (default CHECKPOINT_ROOT/.../IDM_gr1)
  GR00T_BASE_MODEL          Base model path/id (default nvidia/GR00T-N1-2B)
  DATA_CONFIG / EMBODIMENT_TAG

Success predicates (real run):
  - generated MP4 count == expected episodes and files non-empty
  - LeRobot parquet episode count == expected
  - IDM output has meta/modality.json and matching episode count
  - finetune dir contains checkpoint-$MAX_STEPS

Never downloads datasets or checkpoints implicitly.
Without --execute, non-dry-run stages print a plan and exit 3.
EOF
}

if [[ $# -eq 0 ]]; then
  DRY_RUN=1
fi

while [[ $# -gt 0 ]]; do
  case "$1" in
    --data-root) DATA_ROOT=$2; shift 2 ;;
    --checkpoint-root) CHECKPOINT_ROOT=$2; shift 2 ;;
    --output-root) OUTPUT_ROOT=$2; shift 2 ;;
    --upstream-repo) UPSTREAM_REPO=$2; shift 2 ;;
    --max-steps) MAX_STEPS=$2; shift 2 ;;
    --batch-size) BATCH_SIZE=$2; shift 2 ;;
    --num-gpus) NUM_GPUS=$2; shift 2 ;;
    --expected-episodes) EXPECTED_EPISODES=$2; shift 2 ;;
    --stage) STAGE=$2; shift 2 ;;
    --fixture) FIXTURE=$2; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --execute) EXECUTE=1; shift ;;
    --allow-overwrite) ALLOW_OVERWRITE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 2 ;;
  esac
done

if [[ -n "$FIXTURE" ]]; then
  DATA_ROOT=${DATA_ROOT:-$FIXTURE/inputs}
  OUTPUT_ROOT=${OUTPUT_ROOT:-$FIXTURE/outputs}
  CHECKPOINT_ROOT=${CHECKPOINT_ROOT:-$FIXTURE/checkpoints}
  UPSTREAM_REPO=${UPSTREAM_REPO:-$FIXTURE/upstream_stub}
  EXPECTED_EPISODES=${EXPECTED_EPISODES:-1}
fi

require_var() {
  local name=$1
  local value=$2
  if [[ -z "$value" ]]; then
    echo "Missing required path: $name" >&2
    exit 2
  fi
}

refuse_nonempty() {
  local target=$1
  if (( ALLOW_OVERWRITE )); then
    return 0
  fi
  if [[ -e "$target" ]] && find "$target" -mindepth 1 -print -quit 2>/dev/null | grep -q .; then
    echo "Refusing to overwrite non-empty path: $target" >&2
    exit 1
  fi
}

mark_done() {
  local marker=$1
  mkdir -p "$(dirname "$marker")"
  date -Is > "$marker"
}

require_execute() {
  local stage=$1
  if (( ! EXECUTE )); then
    echo "[$stage] plan only. Re-run with --execute to invoke upstream." >&2
    exit 3
  fi
}

resolve_idm_checkpoint() {
  if [[ -n "$IDM_CHECKPOINT" ]]; then
    echo "$IDM_CHECKPOINT"
    return 0
  fi
  local local_ckpt="$CHECKPOINT_ROOT/seonghyeonye/IDM_gr1"
  if [[ -d "$local_ckpt" ]]; then
    echo "$local_ckpt"
  else
    echo "seonghyeonye/IDM_gr1"
  fi
}

stage_prepare() {
  echo "[prepare] DATA_ROOT=$DATA_ROOT OUTPUT_ROOT=$OUTPUT_ROOT"
  if (( DRY_RUN )); then
    echo "[prepare] dry-run OK"
    return 0
  fi
  require_var DATA_ROOT "$DATA_ROOT"
  require_var OUTPUT_ROOT "$OUTPUT_ROOT"
  test -d "$DATA_ROOT"
  mkdir -p "$OUTPUT_ROOT"/{videos,run,logs,finetune}
  mark_done "$OUTPUT_ROOT/run/.prepare_done"
}

stage_generate() {
  echo "[generate] Cosmos / DreamGen video generation via UPSTREAM_REPO=$UPSTREAM_REPO"
  if (( DRY_RUN )); then
    echo "[generate] dry-run: would write videos under $OUTPUT_ROOT/videos"
    return 0
  fi
  require_var UPSTREAM_REPO "$UPSTREAM_REPO"
  require_var CHECKPOINT_ROOT "$CHECKPOINT_ROOT"
  require_var OUTPUT_ROOT "$OUTPUT_ROOT"
  refuse_nonempty "$OUTPUT_ROOT/videos"
  mkdir -p "$OUTPUT_ROOT/videos"
  echo "[generate] plan: run cosmos-predict2 DreamGen inference, write MP4s to $OUTPUT_ROOT/videos"
  echo "[generate] set GENERATE_CMD to your pinned cosmos-predict2 inference command, then --execute"
  if [[ -z "$GENERATE_CMD" ]]; then
    echo "[generate] GENERATE_CMD unset; see nvidia-cosmos/cosmos-predict2 post-training_video2world_gr00t.md" >&2
    require_execute generate
  fi
  require_execute generate
  echo "[generate] executing GENERATE_CMD"
  bash -lc "$GENERATE_CMD"
  local count
  count=$(find "$OUTPUT_ROOT/videos" -type f -name '*.mp4' | wc -l | tr -d ' ')
  echo "[generate] mp4_count=$count expected=$EXPECTED_EPISODES"
  if [[ "$count" -lt 1 ]]; then
    echo "[generate] no MP4 files under $OUTPUT_ROOT/videos" >&2
    exit 1
  fi
  mark_done "$OUTPUT_ROOT/run/.generate_done"
}

stage_lerobot() {
  echo "[lerobot] convert generated videos -> LeRobot dataset"
  if (( DRY_RUN )); then
    echo "[lerobot] dry-run OK"
    return 0
  fi
  require_var UPSTREAM_REPO "$UPSTREAM_REPO"
  require_var OUTPUT_ROOT "$OUTPUT_ROOT"
  refuse_nonempty "$OUTPUT_ROOT/run/unified.data"
  local convert_py="$UPSTREAM_REPO/IDM_dump/convert_directory.py"
  local raw_py="$UPSTREAM_REPO/IDM_dump/raw_to_lerobot.py"
  echo "[lerobot] plan:"
  echo "  1) $PYTHON_BIN $convert_py --input_dir $OUTPUT_ROOT/videos --output_dir $OUTPUT_ROOT/run/videos_step3"
  echo "  2) embodiment preprocess (IDM_dump/scripts/preprocess/*.sh) as needed"
  echo "  3) $PYTHON_BIN $raw_py --input_dir <split_dir> --output_dir $OUTPUT_ROOT/run/unified.data --cosmos_predict2"
  if [[ ! -f "$convert_py" || ! -f "$raw_py" ]]; then
    echo "[lerobot] missing upstream IDM_dump scripts under $UPSTREAM_REPO" >&2
    exit 2
  fi
  require_execute lerobot
  mkdir -p "$OUTPUT_ROOT/run"
  (cd "$UPSTREAM_REPO" && "$PYTHON_BIN" IDM_dump/convert_directory.py \
    --input_dir "$OUTPUT_ROOT/videos" \
    --output_dir "$OUTPUT_ROOT/run/videos_step3")
  # Embodiment-specific split/preprocess stays host-owned; if already prepared, accept a prepared input dir.
  local prepared="${LEROBOT_INPUT_DIR:-$OUTPUT_ROOT/run/videos_step3}"
  if [[ ! -d "$prepared" ]]; then
    echo "[lerobot] missing prepared input dir: $prepared" >&2
    exit 2
  fi
  (cd "$UPSTREAM_REPO" && "$PYTHON_BIN" IDM_dump/raw_to_lerobot.py \
    --input_dir "$prepared" \
    --output_dir "$OUTPUT_ROOT/run/unified.data" \
    --cosmos_predict2)
  mark_done "$OUTPUT_ROOT/run/.lerobot_done"
}

stage_idm() {
  echo "[idm] dump_idm_actions -> unified.data_idm"
  if (( DRY_RUN )); then
    echo "[idm] dry-run OK"
    return 0
  fi
  require_var UPSTREAM_REPO "$UPSTREAM_REPO"
  require_var OUTPUT_ROOT "$OUTPUT_ROOT"
  require_var CHECKPOINT_ROOT "$CHECKPOINT_ROOT"
  refuse_nonempty "$OUTPUT_ROOT/run/unified.data_idm"
  local dump_py="$UPSTREAM_REPO/IDM_dump/dump_idm_actions.py"
  local dataset="$OUTPUT_ROOT/run/unified.data"
  local out="$OUTPUT_ROOT/run/unified.data_idm"
  local ckpt
  ckpt=$(resolve_idm_checkpoint)
  echo "[idm] plan: $PYTHON_BIN $dump_py --checkpoint $ckpt --dataset $dataset --output_dir $out --num_gpus $NUM_GPUS"
  if [[ ! -f "$dump_py" ]]; then
    echo "[idm] missing $dump_py" >&2
    exit 2
  fi
  if [[ ! -d "$dataset" ]]; then
    echo "[idm] missing LeRobot dataset: $dataset (run lerobot stage first)" >&2
    exit 2
  fi
  require_execute idm
  (cd "$UPSTREAM_REPO" && "$PYTHON_BIN" IDM_dump/dump_idm_actions.py \
    --checkpoint "$ckpt" \
    --dataset "$dataset" \
    --output_dir "$out" \
    --num_gpus "$NUM_GPUS")
  mark_done "$OUTPUT_ROOT/run/.idm_done"
}

stage_finetune() {
  echo "[finetune] gr00t_finetune.py max_steps=$MAX_STEPS gpus=$NUM_GPUS"
  if (( DRY_RUN )); then
    echo "[finetune] dry-run OK (claims 20k steps only when real log reaches MAX_STEPS)"
    return 0
  fi
  require_var UPSTREAM_REPO "$UPSTREAM_REPO"
  require_var OUTPUT_ROOT "$OUTPUT_ROOT"
  refuse_nonempty "$OUTPUT_ROOT/finetune"
  local ft_py="$UPSTREAM_REPO/scripts/gr00t_finetune.py"
  local dataset="$OUTPUT_ROOT/run/unified.data_idm"
  echo "[finetune] plan: PYTHONPATH=. $PYTHON_BIN $ft_py --dataset-path $dataset --output-dir $OUTPUT_ROOT/finetune --max-steps $MAX_STEPS --batch-size $BATCH_SIZE --num-gpus $NUM_GPUS --data-config $DATA_CONFIG --embodiment-tag $EMBODIMENT_TAG --base-model-path $GR00T_BASE_MODEL --save-steps $SAVE_STEPS"
  if [[ ! -f "$ft_py" ]]; then
    echo "[finetune] missing $ft_py" >&2
    exit 2
  fi
  if [[ ! -d "$dataset" ]]; then
    echo "[finetune] missing IDM dataset: $dataset (run idm stage first)" >&2
    exit 2
  fi
  require_execute finetune
  mkdir -p "$OUTPUT_ROOT/finetune"
  (cd "$UPSTREAM_REPO" && PYTHONPATH=. "$PYTHON_BIN" scripts/gr00t_finetune.py \
    --dataset-path "$dataset" \
    --output-dir "$OUTPUT_ROOT/finetune" \
    --max-steps "$MAX_STEPS" \
    --batch-size "$BATCH_SIZE" \
    --num-gpus "$NUM_GPUS" \
    --data-config "$DATA_CONFIG" \
    --embodiment-tag "$EMBODIMENT_TAG" \
    --base-model-path "$GR00T_BASE_MODEL" \
    --save-steps "$SAVE_STEPS")
  mark_done "$OUTPUT_ROOT/run/.finetune_done"
}

echo "repo_root=$REPO_ROOT dry_run=$DRY_RUN execute=$EXECUTE stage=$STAGE"
echo "resolved: DATA_ROOT=${DATA_ROOT:-<unset>} CHECKPOINT_ROOT=${CHECKPOINT_ROOT:-<unset>} OUTPUT_ROOT=${OUTPUT_ROOT:-<unset>} UPSTREAM_REPO=${UPSTREAM_REPO:-<unset>}"

case "$STAGE" in
  all)
    stage_prepare
    stage_generate
    stage_lerobot
    stage_idm
    stage_finetune
    ;;
  prepare) stage_prepare ;;
  generate) stage_prepare; stage_generate ;;
  lerobot) stage_lerobot ;;
  idm) stage_idm ;;
  finetune) stage_finetune ;;
  *) echo "Unknown stage: $STAGE" >&2; exit 2 ;;
esac

echo "DONE stage=$STAGE dry_run=$DRY_RUN execute=$EXECUTE"
