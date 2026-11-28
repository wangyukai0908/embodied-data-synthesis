# VLA and WAM: offline training and online deployment

This note clarifies deployment boundaries for both model classes in the data pipeline. WAM is not a fixed architecture; real-time behavior depends on the concrete implementation.

## Conceptual differences

| Dimension | VLA | WAM |
|---|---|---|
| Primary role | Vision, language, and state to actions | World representation or visual dynamics to actions; may predict the future then decode |
| Offline training inputs | Embodied trajectories with task text and actions | Trajectories, video representations, state, and actions—implementation-dependent |
| Online outputs | Action chunks executed on the control cycle | Direct action chunks, or world-model rollout then action output |
| Relation to this repo’s data | GR00T is a validated consumer | WAM is a reference consumer; no end-to-end evidence in this repo yet |

IDM points the other way: it recovers pseudo-actions from multi-frame visual change for data production. VLA/WAM actions are control outputs to execute at inference time.

## Offline training path

```text
video / state / language / action / time
        → schema and embodiment alignment
        → DataLoader
        → VLA or WAM training
        → checkpoint
        → offline error and data-quality checks
```

Offline training can finish without a robot connection, but action dims, control frequency, normalization statistics, and embodiment tags must be preserved. Falling loss only means optimization is healthy—not that online control works.

## Online deployment path

```text
current observation + task language + proprioceptive state
        → local inference
        → action chunk
        → action-range / safety constraints
        → robot execution
        → new observation and next inference cycle
```

VLA can usually use a direct “observation → action chunk” online interface. A WAM that decodes world features straight to actions can use the same pattern; if it must first roll out the world model, compare candidate futures, then pick an action, VRAM, latency, and engineering complexity rise sharply.

## Deployment metrics that must be measured

1. Single-inference latency and end-to-end control cycle time.
2. Action-chunk length, execution fraction, and replan frequency.
3. Camera frame rate, timestamp lag, and dropped-frame handling.
4. Action dims, coordinate frames, normalization, and range limits.
5. Abnormal-observation, model-timeout, and safe-stop policies.
6. Sim rollout, real-robot success rate, robustness, and cross-scene generalization.

## Interpretation for this repo’s cases

- DreamGen → IDM → LeRobot → GR00T validates offline data ingestion and a 20k-step fine-tuning interface.
- Cosmos action-conditioned validates the offline “real-action condition → future video” inference interface.
- Neither validates online real-robot control gains.
- WAM is only an interface-design and follow-up validation target for now—not a deployed system.
