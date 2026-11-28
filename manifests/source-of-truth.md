# Source of truth

This repository treats the following as the **only** canonical presentation narrative.

| Role | Artifact | In Git? | Notes |
|---|---|---|---|
| Final deck | `Embodied-Data-Synthesis-Methods-Company-Presentation-Final.pptx` (historical Chinese basename on desktop) | **No** | Local/desktop reference only; binaries stay out of Git until redistribution rights are confirmed |
| Content source | `docs/presentation-source.md` (migrated from formal presentation v2 PPT edit draft) | Yes | 44-slide final content source: 40-slide baseline plus four explanatory insertions, four Parts |
| Research survey | `docs/research-survey.md` (migrated from the local research survey draft) | Yes | Evidence vocabulary and claim boundaries |

## Older decks / drafts (reference-only)

Do **not** use these as narrative sources of truth:

- Any `*-v1*`, `*-v4*`, illustrated-edition drafts, or intermediate PPT builders under `_ppt_build/`
- Temporary handoff notes under AppData or `99_Temp/`
- NDJSON inspect dumps that embed private absolute paths

## Four-Part structure (must be preserved)

| Part | Theme |
|---|---|
| Part 1 | Why synthesis is needed; industry-chain position |
| Part 2 | Trainable trajectory data contract |
| Part 3 | Method taxonomy, action supervision, evaluation gates |
| Part 4 | DreamGen / GR00T / Cosmos engineering validation and boundaries |

## Claim vocabulary (must stay separate)

| Claim type | Means | Does not mean |
|---|---|---|
| Video generation complete | MP4 files exist and decode | Task success |
| IDM writeback | Pseudo-actions in LeRobot schema | Sensor ground truth |
| GR00T N steps | Training interface/run reached N steps | Policy gain |
| Bridge test/13 | Action-conditioned video generation ran | Embodiment transfer / policy eval |

Captured: 2026-08-28
