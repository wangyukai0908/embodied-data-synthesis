# IDM vs WAM: interface direction

This source explains where the two sit in the pipeline. Both may emit actions, but input semantics, training use, and evidence boundaries differ.

## One-line direction

```text
IDM: multi-frame visual change already observed + embodiment  --inverse dynamics-->  pseudo action chunk
WAM: current vision / world representation + language/state  --policy decode-->      direct action chunk
```

## Comparison table

| Dimension | IDM | WAM |
|---|---|---|
| Pipeline role | Data production / label completion | Policy or action prediction |
| Primary inputs | Multi-timestep vision, embodiment conditions, state if needed | Current vision or world features, language, state, embodiment tags |
| Primary outputs | Fixed-length action chunk written back into a LeRobot episode | Direct action prediction, or actions decoded from world features |
| Learning problem | From observation change, infer “what may have been executed” | From current observation and task intent, predict “what to do next” |
| Action ground truth | Usually model pseudo-labels; DreamGen route is not sensor GT | Training relies on structured trajectory actions; inference emits actions to execute |
| Role for action-free video | Can restore action supervision, with quality gates | Cannot automatically turn action-free video into reliable GT without separate action labels or objectives |
| Key checks before VLA/WAM | Denormalization, field recovery, window averaging, action–vision consistency | Feature layer, input frame count, action dim, time window, statistics, embodiment schema |
| Evidence in this casebook | S2/S3: writeback and DataLoader read for 126 episodes | S9: reference consumer only; DreamGen end-to-end WAM training not verified |

## Diagram suitable for slides

```text
            Data-production stage                      Policy / control stage

multi-frame video --> IDM --> pseudo action chunk --> LeRobot / VLA training data
                                                    |
current obs + language + state ------------------> WAM --> direct action chunk --> execute
```

The critical difference between the two arrows: IDM actions complete supervision for data; WAM actions are control outputs to execute at inference. Sharing the phrase `action chunk` does not make them the same model or the same evidence class.

## Interface acceptance order

1. **Schema**: `observation`, `state`, `action`, `timestamp`, and `episode` fields are complete.
2. **Dimensions**: action dim, frame count, window length, and control frequency match.
3. **Values**: normalization / denormalization is correct; no NaNs, out-of-range values, or spikes.
4. **Semantics**: action direction matches visual change, embodiment, and coordinate frames.
5. **Downstream**: offline error first, then simulation / real-robot rollout, then comparison to a real-data baseline.

Passing the first four steps only shows that the interface and labels are usable. Only step five — success, robustness, and generalization — can support “the data produced control gain.”

## Provenance

- IDM data pipeline: [`evidence/flowcharts/page14_idm_gr00t_pipelines/idm_01_data_pipeline.mmd`](../evidence/flowcharts/page14_idm_gr00t_pipelines/idm_01_data_pipeline.mmd).
- GR00T consuming trajectories: [`evidence/flowcharts/page14_idm_gr00t_pipelines/gr00t_pipeline.mmd`](../evidence/flowcharts/page14_idm_gr00t_pipelines/gr00t_pipeline.mmd).
- Unified claim status: [`manifests/claim-status.md`](../manifests/claim-status.md), especially S2, S3, S9.
- WAM reference slides in the deck: `docs/assets/pkg_image30.png`–`pkg_image32.png`; images explain architecture only and do not mean this casebook completed training.
