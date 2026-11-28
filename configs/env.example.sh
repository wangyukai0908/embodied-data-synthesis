# Copy to a local (gitignored) path and fill in real directories.
# Example: source configs/env.local.sh

export DATA_ROOT="${DATA_ROOT:-/path/to/eval175-or-inputs}"
export CHECKPOINT_ROOT="${CHECKPOINT_ROOT:-/path/to/checkpoints}"
export OUTPUT_ROOT="${OUTPUT_ROOT:-/path/to/outputs}"
export UPSTREAM_REPO="${UPSTREAM_REPO:-/path/to/GR00T-Dreams-or-cosmos-predict2}"

# Optional DreamGen generation override (required for --execute generate)
# export GENERATE_CMD='bash /path/to/your/cosmos_dreamgen_infer.sh'

# Optional tuning
# export MAX_STEPS=20000
# export BATCH_SIZE=8
# export NUM_GPUS=2
# export EXPECTED_EPISODES=126
# export IDM_CHECKPOINT="${CHECKPOINT_ROOT}/seonghyeonye/IDM_gr1"
# export GR00T_BASE_MODEL=nvidia/GR00T-N1-2B
